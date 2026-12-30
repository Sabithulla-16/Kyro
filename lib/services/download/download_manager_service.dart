import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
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

/// Manages persistent, resumable multi-gigabyte GGUF downloads with HTTP Range
/// verification, revision pinning, redirect-safe Hugging Face auth, and Android
/// foreground notification updates (`com.localmind/downloads`).
class ModelDownloadManager {
  ModelDownloadManager({
    required AppDatabase db,
    required ModelStorageService storage,
    required ModelInstallationService installer,
    required SecureTokenService tokenService,
    Dio? dio,
  }) : _db = db,
       _storage = storage,
       _installer = installer,
       _tokenService = tokenService,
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
  final Dio _dio;
  final _uuid = const Uuid();

  static const MethodChannel _fgChannel = MethodChannel(
    'com.localmind/downloads',
  );
  static const String _hfHost = 'huggingface.co';

  final Map<String, CancelToken> _cancelTokens = {};
  final Map<String, ActiveTransferStats> stats = {};
  final ValueNotifier<int> statsTick = ValueNotifier<int>(0);

  /// Enqueues all files (shards + optional mmproj) for a selected [ModelVariant].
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

    final filesToDownload = <(HfRepoFile file, String fileType)>[
      for (final f in variant.files) (f, variant.isSplit ? 'shard' : 'model'),
      if (variant.projectorFile != null) (variant.projectorFile!, 'mmproj'),
    ];

    final ids = <String>[];
    for (final (file, fileType) in filesToDownload) {
      final id = _uuid.v4();
      final url = GgufParser.buildDownloadUrl(
        repoId: details.summary.id,
        revision: details.revision,
        filepath: file.path,
      );
      final tempPath = p.join(tempDir.path, '${modelId}_${file.filename}.part');
      final finalPath = p.join(modelDir.path, file.filename);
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

    // Start the first queued file automatically.
    if (ids.isNotEmpty) {
      unawaited(startOrResume(ids.first));
    }
    return ids;
  }

  Future<void> startOrResume(String downloadId) async {
    if (_cancelTokens.containsKey(downloadId)) return;
    final record = await (_db.select(
      _db.downloads,
    )..where((d) => d.id.equals(downloadId))).getSingleOrNull();
    if (record == null) return;

    final cancelToken = CancelToken();
    _cancelTokens[downloadId] = cancelToken;

    await _updateStatus(downloadId, 'downloading');
    await _notifyAndroidService(
      active: true,
      title: 'Downloading ${record.modelName}',
      subtitle: record.filename,
      progress: 0,
    );

    try {
      final tempFile = File(record.temporaryPath);
      if (!await tempFile.parent.exists()) {
        await tempFile.parent.create(recursive: true);
      }

      var existingBytes = await tempFile.exists() ? await tempFile.length() : 0;
      final resolved = await _resolveRedirectSafe(
        Uri.parse(record.downloadUrl),
        rangeStart: existingBytes > 0 ? existingBytes : null,
        cancelToken: cancelToken,
      );

      final statusCode = resolved.statusCode ?? 0;
      // Only append if the server explicitly honoured our HTTP Range request (206).
      final appendMode = existingBytes > 0 && statusCode == 206;
      if (existingBytes > 0 && !appendMode) {
        AppLogger.instance.warning(
          'Download',
          'Server returned HTTP $statusCode instead of 206; restarting ${record.filename}',
        );
        existingBytes = 0;
      }

      final stream = resolved.data?.stream;
      if (stream == null) {
        throw Exception('Empty response stream for ${record.filename}');
      }

      final sink = tempFile.openWrite(
        mode: appendMode ? FileMode.append : FileMode.write,
      );

      var downloaded = existingBytes;
      var windowBytes = 0;
      var lastSample = DateTime.now();
      var lastDbWrite = DateTime.now();
      final total = record.totalBytes > 0
          ? record.totalBytes
          : _parseTotalFromHeaders(resolved.headers, existingBytes);

      try {
        await for (final chunk in stream) {
          if (cancelToken.isCancelled) break;
          sink.add(chunk);
          downloaded += chunk.length;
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

            final pct = total > 0 ? ((downloaded / total) * 100).round() : 0;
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

      if (cancelToken.isCancelled) {
        return;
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
      await _startNextQueued();
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) return;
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
      AppLogger.instance.error('Download', 'Failed ${record.filename}: $e');
      await _updateStatus(downloadId, 'failed', errorMessage: e.toString());
    } finally {
      _cancelTokens.remove(downloadId);
      stats.remove(downloadId);
      statsTick.value++;
      if (_cancelTokens.isEmpty) {
        await _notifyAndroidService(
          active: false,
          title: 'Downloads idle',
          subtitle: '',
          progress: 0,
        );
      }
    }
  }

  Future<void> pause(String downloadId) async {
    _cancelTokens[downloadId]?.cancel('Paused by user');
    _cancelTokens.remove(downloadId);
    await _updateStatus(downloadId, 'paused');
  }

  Future<void> cancel(String downloadId) async {
    _cancelTokens[downloadId]?.cancel('Cancelled by user');
    _cancelTokens.remove(downloadId);
    final record = await (_db.select(
      _db.downloads,
    )..where((d) => d.id.equals(downloadId))).getSingleOrNull();
    if (record != null) {
      final f = File(record.temporaryPath);
      if (await f.exists()) await f.delete();
    }
    // Remove cancelled download row immediately so it disappears from the list.
    await (_db.delete(
      _db.downloads,
    )..where((d) => d.id.equals(downloadId))).go();
  }

  Future<void> pauseAll() async {
    for (final id in _cancelTokens.keys.toList()) {
      await pause(id);
    }
  }

  Future<void> clearCompleted() async {
    await (_db.delete(
      _db.downloads,
    )..where((d) => d.status.isIn(const ['completed', 'cancelled']))).go();
  }

  Future<void> _startNextQueued() async {
    final next =
        await (_db.select(_db.downloads)
              ..where((d) => d.status.equals('queued'))
              ..orderBy([(d) => OrderingTerm.asc(d.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    if (next != null) {
      unawaited(startOrResume(next.id));
    }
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

      if (code >= 400) {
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
