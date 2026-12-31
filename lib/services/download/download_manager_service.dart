import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/utils/app_logger.dart';
import '../discovery/gguf_parser.dart';
import '../discovery/hf_models.dart';
import '../installation/model_installation_service.dart';
import '../storage/model_storage_service.dart';
import '../storage/secure_token_service.dart';

@immutable
class ActiveTransferStats {
  const ActiveTransferStats({
    required this.downloadId,
    required this.bytesPerSecond,
    required this.downloadedBytes,
    required this.totalBytes,
  });

  final String downloadId;
  final double bytesPerSecond;
  final int downloadedBytes;
  final int totalBytes;

  double get progress =>
      totalBytes > 0 ? (downloadedBytes / totalBytes).clamp(0.0, 1.0) : 0.0;
}

/// Manages persistent, resumable multi-gigabyte GGUF downloads with:
/// - Centralized concurrency-enforced queue scheduler
/// - Independent active-operation tracking (slot released only after finish)
/// - Whole-group cancellation (waits for sink close before deleting temp files)
/// - Validated HTTP 206 `Content-Range` offsets and HTTP 416 handling
/// - Bounded retries with exponential backoff and max delay cap
/// - Redirect-safe Hugging Face auth (`huggingface.co` only)
/// - Android foreground notification updates (`com.localmind/downloads`)
class ModelDownloadManager {
  ModelDownloadManager({
    required AppDatabase db,
    required ModelStorageService storage,
    required ModelInstallationService installer,
    required SecureTokenService tokenService,
    Dio? dio,
    int maxConcurrentDownloads = 2,
    int maxRetries = 3,
    Duration maxBackoff = const Duration(seconds: 30),
  }) : _db = db,
       _storage = storage,
       _installer = installer,
       _tokenService = tokenService,
       _maxConcurrentDownloads = maxConcurrentDownloads.clamp(1, 4),
       _maxRetries = maxRetries.clamp(0, 5),
       _maxBackoff = maxBackoff,
       _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 25),
               receiveTimeout: const Duration(minutes: 5),
               followRedirects: false,
             ),
           );

  final AppDatabase _db;
  final ModelStorageService _storage;
  final ModelInstallationService _installer;
  final SecureTokenService _tokenService;
  final int _maxConcurrentDownloads;
  final int _maxRetries;
  final Duration _maxBackoff;
  final Dio _dio;
  final _uuid = const Uuid();

  static const MethodChannel _fgChannel = MethodChannel(
    'com.localmind/downloads',
  );
  static const String _hfHost = 'huggingface.co';

  /// Active running futures — a concurrency slot stays occupied until the
  /// corresponding future completes in `finally`.
  final Map<String, Future<void>> _activeOps = {};
  final Map<String, CancelToken> _cancelTokens = {};
  final Set<String> _cancellingIds = {};
  final Set<String> _pausingIds = {};

  bool _scheduling = false;
  bool _rescheduleRequested = false;

  final Map<String, ActiveTransferStats> stats = {};
  final ValueNotifier<int> statsTick = ValueNotifier<int>(0);

  @visibleForTesting
  int get activeOperationCount => _activeOps.length;

  /// Enqueues all files (shards + optional mmproj) for a selected [ModelVariant]
  /// and persists the full installation manifest before scheduling.
  Future<List<String>> enqueueVariant({
    required HfModelDetails details,
    required ModelVariant variant,
  }) async {
    final modelId = '${details.summary.id}::${variant.quantization}'.replaceAll(
      '/',
      '__',
    );
    final tempDir = await _storage.tempDownloadsDir;
    final modelDir = await _storage.modelDirFor(modelId);

    final filesToDownload =
        <(HfRepoFile file, String fileType, bool isRequired)>[
          for (final f in variant.files)
            (f, variant.isSplit ? 'shard' : 'model', true),
          if (variant.projectorFile != null)
            (variant.projectorFile!, 'mmproj', false),
        ];

    await _installer.registerManifest(
      modelId: modelId,
      revision: details.revision,
      files: [
        for (final (f, fileType, isRequired) in filesToDownload)
          (
            filename: f.filename,
            fileType: fileType,
            expectedSize: f.sizeBytes,
            expectedSha256: f.sha256,
            isRequired: isRequired,
          ),
      ],
    );

    final ids = <String>[];
    for (final (file, fileType, _) in filesToDownload) {
      // Prevent duplicate downloads for identical model file + pinned revision.
      final existing =
          await (_db.select(_db.downloads)..where(
                (d) =>
                    d.modelId.equals(modelId) &
                    d.filename.equals(file.filename) &
                    d.revision.equals(details.revision) &
                    d.status.isNotIn(const ['failed', 'cancelled']),
              ))
              .getSingleOrNull();
      if (existing != null) {
        ids.add(existing.id);
        continue;
      }

      final id = _uuid.v4();
      final url = GgufParser.buildDownloadUrl(
        repoId: details.summary.id,
        revision: details.revision,
        filepath: file.path,
      );
      final tempPath = _storage.resolveSafeChildPath(
        tempDir,
        '${modelId}_${file.filename}.part',
      );
      final finalPath = _storage.resolveSafeChildPath(modelDir, file.filename);
      final now = DateTime.now();

      await _db
          .into(_db.downloads)
          .insert(
            DownloadsCompanion.insert(
              id: id,
              repositoryId: details.summary.id,
              modelId: modelId,
              modelName: details.summary.displayName,
              publisher: Value(details.summary.owner),
              quantization: Value(variant.quantization),
              modelType: Value(details.summary.modelType.name),
              fileType: Value(fileType),
              revision: Value(details.revision),
              filename: file.filename,
              downloadUrl: url,
              expectedSha256: Value(file.sha256),
              temporaryPath: tempPath,
              finalPath: finalPath,
              totalBytes: Value(file.sizeBytes),
              status: const Value('queued'),
              createdAt: now,
              updatedAt: now,
            ),
          );
      ids.add(id);
    }

    await _scheduleQueue();
    return ids;
  }

  /// Requests a download to start or resume through the centralized scheduler.
  /// Never bypasses `maxConcurrentDownloads`.
  Future<void> startOrResume(String downloadId) async {
    if (_activeOps.containsKey(downloadId)) return;
    final record = await (_db.select(
      _db.downloads,
    )..where((d) => d.id.equals(downloadId))).getSingleOrNull();
    if (record == null || record.status == 'completed') return;

    await _updateStatus(downloadId, 'queued');
    await _scheduleQueue();
  }

  /// Centralized re-entrancy-safe scheduler.
  Future<void> _scheduleQueue() async {
    if (_scheduling) {
      _rescheduleRequested = true;
      return;
    }
    _scheduling = true;
    try {
      do {
        _rescheduleRequested = false;
        final availableSlots = _maxConcurrentDownloads - _activeOps.length;
        if (availableSlots <= 0) continue;

        final queued =
            await (_db.select(_db.downloads)
                  ..where((d) => d.status.equals('queued'))
                  ..orderBy([(d) => OrderingTerm.asc(d.createdAt)])
                  ..limit(availableSlots * 2))
                .get();

        var started = 0;
        for (final row in queued) {
          if (started >= availableSlots) break;
          if (_activeOps.containsKey(row.id) ||
              _cancellingIds.contains(row.id)) {
            continue;
          }
          _launchOperation(row);
          started++;
        }
      } while (_rescheduleRequested);
    } finally {
      _scheduling = false;
    }
  }

  void _launchOperation(Download record) {
    final cancelToken = CancelToken();
    _cancelTokens[record.id] = cancelToken;
    final future = _runDownload(record, cancelToken);
    _activeOps[record.id] = future;
    unawaited(
      future.whenComplete(() async {
        _activeOps.remove(record.id);
        _cancelTokens.remove(record.id);
        _cancellingIds.remove(record.id);
        _pausingIds.remove(record.id);
        stats.remove(record.id);
        statsTick.value++;
        if (_activeOps.isEmpty) {
          await _notifyAndroidService(
            active: false,
            title: 'Downloads idle',
            subtitle: '',
            progress: 0,
          );
        }
        await _scheduleQueue();
      }),
    );
  }

  Future<void> _runDownload(Download record, CancelToken cancelToken) async {
    final downloadId = record.id;
    try {
      await _updateStatus(downloadId, 'downloading');
      await _notifyAndroidService(
        active: true,
        title: 'Downloading ${record.modelName}',
        subtitle: record.filename,
        progress: 0,
      );

      final tempFile = File(record.temporaryPath);
      if (!await tempFile.parent.exists()) {
        await tempFile.parent.create(recursive: true);
      }

      var downloaded = await tempFile.exists() ? await tempFile.length() : 0;
      var total = record.totalBytes;
      var attempt = 0;
      var alreadyCompleteFrom416 = false;

      while (!cancelToken.isCancelled) {
        try {
          final resolved = await _resolveRedirectSafe(
            Uri.parse(record.downloadUrl),
            rangeStart: downloaded > 0 ? downloaded : null,
            cancelToken: cancelToken,
          );

          final statusCode = resolved.statusCode ?? 0;

          // Handle HTTP 416 Range Not Satisfiable safely.
          if (statusCode == 416) {
            final currentLen = await tempFile.exists()
                ? await tempFile.length()
                : 0;
            if (record.totalBytes > 0 && currentLen == record.totalBytes) {
              try {
                await _installer.validateFile(
                  file: tempFile,
                  filename: record.filename,
                  expectedBytes: record.totalBytes,
                  expectedSha256: record.expectedSha256,
                );
                downloaded = currentLen;
                alreadyCompleteFrom416 = true;
                break;
              } catch (_) {
                // Corrupt partial file matching length — restart cleanly.
              }
            }
            AppLogger.instance.warning(
              'Download',
              'HTTP 416 for ${record.filename}; restarting from byte 0',
            );
            if (await tempFile.exists()) await tempFile.delete();
            downloaded = 0;
            attempt++;
            if (attempt > _maxRetries) {
              throw DioException(
                requestOptions: resolved.requestOptions,
                response: resolved,
                message: 'Range request failed repeatedly (HTTP 416).',
              );
            }
            continue;
          }

          // Validate HTTP 206 Content-Range starting offset before appending.
          final rangeStart = parseContentRangeStart(
            resolved.headers.value('content-range'),
          );
          final validPartialAppend =
              downloaded > 0 && statusCode == 206 && rangeStart == downloaded;

          if (downloaded > 0 && !validPartialAppend) {
            AppLogger.instance.warning(
              'Download',
              'Server returned HTTP $statusCode (rangeStart=$rangeStart, requested=$downloaded); restarting ${record.filename}',
            );
            downloaded = 0;
          }

          final stream = resolved.data?.stream;
          if (stream == null) {
            throw Exception('Empty response stream for ${record.filename}');
          }

          final responseContentLength = int.tryParse(
            resolved.headers.value('content-length') ?? '',
          );
          total = total > 0
              ? total
              : _parseTotalFromHeaders(resolved.headers, downloaded);

          final sink = tempFile.openWrite(
            mode: validPartialAppend ? FileMode.append : FileMode.write,
          );
          var windowBytes = 0;
          var streamBytes = 0;
          var lastSample = DateTime.now();
          var lastDbWrite = DateTime.now();

          try {
            await for (final chunk in stream) {
              if (cancelToken.isCancelled) break;
              sink.add(chunk);
              downloaded += chunk.length;
              streamBytes += chunk.length;
              windowBytes += chunk.length;

              final now = DateTime.now();
              final elapsedMs = now.difference(lastSample).inMilliseconds;
              if (elapsedMs >= 500) {
                final bps = windowBytes / (elapsedMs / 1000.0);
                stats[downloadId] = ActiveTransferStats(
                  downloadId: downloadId,
                  bytesPerSecond: bps,
                  downloadedBytes: downloaded,
                  totalBytes: total,
                );
                statsTick.value++;
                windowBytes = 0;
                lastSample = now;

                final pct = total > 0
                    ? ((downloaded / total) * 100).round()
                    : 0;
                await _notifyAndroidService(
                  active: true,
                  title: 'Downloading ${record.modelName}',
                  subtitle: '$pct% · ${record.filename}',
                  progress: pct,
                );
              }

              if (now.difference(lastDbWrite).inMilliseconds >= 1000) {
                await (_db.update(
                  _db.downloads,
                )..where((d) => d.id.equals(downloadId))).write(
                  DownloadsCompanion(
                    downloadedBytes: Value(downloaded),
                    totalBytes: Value(total),
                    updatedAt: Value(now),
                  ),
                );
                lastDbWrite = now;
              }
            }
            await sink.flush();
          } finally {
            await sink.close();
          }

          if (cancelToken.isCancelled) return;

          // Reject incomplete streams when server advertised Content-Length.
          if (responseContentLength != null &&
              responseContentLength > 0 &&
              streamBytes < responseContentLength) {
            throw DioException(
              requestOptions: resolved.requestOptions,
              type: DioExceptionType.receiveTimeout,
              message:
                  'Incomplete stream ($streamBytes of $responseContentLength bytes).',
            );
          }
          break;
        } on DioException catch (e) {
          if (CancelToken.isCancel(e)) return;
          if (!isRetryableDioError(e) || attempt >= _maxRetries) rethrow;
          attempt++;
          final delay = computeBackoffDelay(
            attempt: attempt,
            maxBackoff: _maxBackoff,
            retryAfterHeader: e.response?.headers.value('retry-after'),
          );
          AppLogger.instance.warning(
            'Download',
            'Retrying ${record.filename} (attempt $attempt/$_maxRetries) in ${delay.inMilliseconds}ms',
          );
          await Future<void>.delayed(delay);
        }
      }

      if (cancelToken.isCancelled || _cancellingIds.contains(downloadId)) {
        return;
      }

      if (!alreadyCompleteFrom416 && total > 0 && downloaded != total) {
        throw ModelValidationException(
          'Incomplete download ($downloaded of $total bytes).',
        );
      }

      await (_db.update(
        _db.downloads,
      )..where((d) => d.id.equals(downloadId))).write(
        DownloadsCompanion(
          downloadedBytes: Value(downloaded),
          totalBytes: Value(total > 0 ? total : downloaded),
          status: const Value('verifying'),
          updatedAt: Value(DateTime.now()),
        ),
      );

      final updated = await (_db.select(
        _db.downloads,
      )..where((d) => d.id.equals(downloadId))).getSingle();
      await _updateStatus(downloadId, 'installing');
      await _installer.installDownloadedFile(updated);
      await _updateStatus(downloadId, 'completed');
    } on DioException catch (e) {
      if (CancelToken.isCancel(e) ||
          _cancellingIds.contains(downloadId) ||
          _pausingIds.contains(downloadId)) {
        return;
      }
      AppLogger.instance.error(
        'Download',
        'Failed ${record.filename}: ${e.message}',
      );
      await _updateStatus(
        downloadId,
        'failed',
        errorMessage: e.message ?? 'Network error during download.',
      );
    } catch (e) {
      if (_cancellingIds.contains(downloadId) ||
          _pausingIds.contains(downloadId)) {
        return;
      }
      AppLogger.instance.error('Download', 'Failed ${record.filename}: $e');
      await _updateStatus(downloadId, 'failed', errorMessage: e.toString());
    }
  }

  /// Pauses a download while preserving recoverable partial data on disk.
  Future<void> pause(String downloadId) async {
    _pausingIds.add(downloadId);
    _cancelTokens[downloadId]?.cancel('Paused by user');
    final op = _activeOps[downloadId];
    if (op != null) {
      await op.catchError((_) {});
    }
    await _updateStatus(downloadId, 'paused');
    await _scheduleQueue();
  }

  /// Cancels the entire installation group for [downloadId]:
  /// waits for every active operation in the group to stop and close its sink,
  /// deletes temporary files safely, marks the persisted manifest cancelled,
  /// removes download rows, and schedules the next queued item.
  Future<void> cancel(String downloadId) async {
    final target = await (_db.select(
      _db.downloads,
    )..where((d) => d.id.equals(downloadId))).getSingleOrNull();
    if (target == null) return;

    final groupRows = await (_db.select(
      _db.downloads,
    )..where((d) => d.modelId.equals(target.modelId))).get();

    // Mark & request cancellation for every file in the installation group.
    final activeWaiters = <Future<void>>[];
    for (final row in groupRows) {
      _cancellingIds.add(row.id);
      _cancelTokens[row.id]?.cancel('Cancelled by user');
      final op = _activeOps[row.id];
      if (op != null) activeWaiters.add(op.catchError((_) {}));
    }

    // Wait for ALL active streams/sinks in this group to stop before touching files.
    if (activeWaiters.isNotEmpty) {
      await Future.wait(activeWaiters);
    }

    for (final row in groupRows) {
      if (row.status != 'completed') {
        final f = File(row.temporaryPath);
        if (await f.exists()) {
          try {
            await f.delete();
          } catch (_) {}
        }
      }
      await (_db.delete(_db.downloads)..where((d) => d.id.equals(row.id))).go();
    }

    await _installer.markManifestCancelled(target.modelId);
    await _scheduleQueue();
  }

  Future<void> pauseAll() async {
    final ids = _activeOps.keys.toList(growable: false);
    await Future.wait(ids.map(pause));
  }

  Future<void> clearCompleted() async {
    await (_db.delete(
      _db.downloads,
    )..where((d) => d.status.isIn(const ['completed', 'cancelled']))).go();
  }

  /// Parses the starting byte offset from an HTTP `Content-Range` header
  /// (e.g. `bytes 100-199/500` -> `100`). Returns `null` if invalid.
  static int? parseContentRangeStart(String? header) {
    if (header == null || header.isEmpty) return null;
    final match = RegExp(
      r'^bytes\s+(\d+)-(\d+|\*)/(\d+|\*)$',
      caseSensitive: false,
    ).firstMatch(header.trim());
    if (match == null) return null;
    return int.tryParse(match.group(1)!);
  }

  /// Computes bounded exponential backoff honoring numeric `Retry-After`.
  static Duration computeBackoffDelay({
    required int attempt,
    Duration maxBackoff = const Duration(seconds: 30),
    String? retryAfterHeader,
  }) {
    if (retryAfterHeader != null && retryAfterHeader.trim().isNotEmpty) {
      final secs = int.tryParse(retryAfterHeader.trim());
      if (secs != null && secs > 0) {
        final d = Duration(seconds: secs);
        return d > maxBackoff ? maxBackoff : d;
      }
    }
    final ms = 1000 * math.pow(2, (attempt - 1).clamp(0, 10)).toInt();
    final capped = math.min(ms, maxBackoff.inMilliseconds);
    return Duration(milliseconds: capped);
  }

  static bool isRetryableDioError(DioException e) {
    final code = e.response?.statusCode;
    if (code != null) {
      return code == 429 || (code >= 500 && code < 600);
    }
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError;
  }

  Future<Response<ResponseBody>> _resolveRedirectSafe(
    Uri uri, {
    int? rangeStart,
    required CancelToken cancelToken,
    int maxRedirects = 5,
  }) async {
    var current = uri;
    var redirects = 0;

    while (true) {
      final headers = <String, String>{};
      if (current.host.toLowerCase() == _hfHost) {
        final token = await _tokenService.readHfToken();
        if (token != null && token.isNotEmpty) {
          headers['Authorization'] = 'Bearer $token';
        }
      }
      if (rangeStart != null && rangeStart > 0) {
        headers['Range'] = 'bytes=$rangeStart-';
      }

      final resp = await _dio.getUri<ResponseBody>(
        current,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          headers: headers,
          validateStatus: (s) => s != null && s < 500,
        ),
      );

      final code = resp.statusCode ?? 0;
      if ((code == 301 ||
              code == 302 ||
              code == 303 ||
              code == 307 ||
              code == 308) &&
          redirects < maxRedirects) {
        final loc = resp.headers.value('location');
        if (loc != null && loc.isNotEmpty) {
          current = current.resolve(loc);
          redirects++;
          continue;
        }
      }

      if (code >= 400 && code != 416) {
        throw DioException(
          requestOptions: resp.requestOptions,
          response: resp,
          message: code == 401 || code == 403
              ? 'Access denied (HTTP $code). Check your Hugging Face token.'
              : 'Download failed (HTTP $code).',
        );
      }
      return resp;
    }
  }

  int _parseTotalFromHeaders(Headers headers, int existingBytes) {
    final contentRange = headers.value('content-range');
    if (contentRange != null) {
      final idx = contentRange.lastIndexOf('/');
      if (idx != -1) {
        final parsed = int.tryParse(contentRange.substring(idx + 1).trim());
        if (parsed != null) return parsed;
      }
    }
    final contentLength = int.tryParse(headers.value('content-length') ?? '');
    if (contentLength != null) return contentLength + existingBytes;
    return 0;
  }

  Future<void> _updateStatus(
    String id,
    String status, {
    String? errorMessage,
  }) async {
    await (_db.update(_db.downloads)..where((d) => d.id.equals(id))).write(
      DownloadsCompanion(
        status: Value(status),
        errorMessage: Value(errorMessage),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> _notifyAndroidService({
    required bool active,
    required String title,
    required String subtitle,
    required int progress,
  }) async {
    if (!Platform.isAndroid) return;
    try {
      await _fgChannel.invokeMethod('updateDownloadNotification', {
        'active': active,
        'title': title,
        'subtitle': subtitle,
        'progress': progress,
      });
    } on PlatformException {
      // Non-fatal if OS suppresses foreground service notification.
    } on MissingPluginException {
      // Safe on non-Android hosts.
    }
  }
}
