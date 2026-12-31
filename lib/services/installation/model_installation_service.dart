import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../core/database/app_database.dart';
import '../../core/utils/app_logger.dart';
import '../storage/model_storage_service.dart';

class ModelValidationException implements Exception {
  ModelValidationException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Validates downloaded GGUF files, computes SHA-256 checksums, stages and
/// commits replacements without destroying valid existing models, serializes
/// installation per `modelId`, validates split GGUF groups against persisted
/// `installation_manifests`, and tracks exact total size from `model_files`.
class ModelInstallationService {
  ModelInstallationService({
    required AppDatabase db,
    required ModelStorageService storage,
  }) : _db = db,
       _storage = storage;

  final AppDatabase _db;
  final ModelStorageService _storage;
  final Map<String, Future<void>> _modelLocks = {};

  Future<T> _withModelLock<T>(
    String modelId,
    Future<T> Function() action,
  ) async {
    final prev = _modelLocks[modelId] ?? Future<void>.value();
    final completer = Completer<void>();
    final gate = prev.catchError((_) {}).then((_) => completer.future);
    _modelLocks[modelId] = gate;
    await prev.catchError((_) {});
    try {
      return await action();
    } finally {
      completer.complete();
      if (identical(_modelLocks[modelId], gate)) {
        _modelLocks.remove(modelId);
      }
    }
  }

  /// Persists the expected file manifest for an installation group.
  Future<void> registerManifest({
    required String modelId,
    required String revision,
    required List<
      ({
        String filename,
        String fileType,
        int expectedSize,
        String? expectedSha256,
        bool isRequired,
      })
    >
    files,
  }) async {
    final now = DateTime.now();
    await _db.transaction(() async {
      for (final f in files) {
        await _db
            .into(_db.installationManifests)
            .insertOnConflictUpdate(
              InstallationManifestsCompanion.insert(
                id: '$modelId::${f.filename}',
                modelId: modelId,
                revision: Value(revision),
                filename: f.filename,
                fileType: Value(f.fileType),
                expectedSize: Value(f.expectedSize),
                expectedSha256: Value(f.expectedSha256),
                isRequired: Value(f.isRequired),
                status: const Value('pending'),
                updatedAt: now,
              ),
            );
      }
    });
  }

  /// Marks all manifest entries for [modelId] as cancelled and ensures the
  /// model row is not marked installed when an incomplete group is cancelled.
  Future<void> markManifestCancelled(String modelId) async {
    await _withModelLock(modelId, () async {
      final now = DateTime.now();
      await _db.transaction(() async {
        await (_db.update(
          _db.installationManifests,
        )..where((m) => m.modelId.equals(modelId))).write(
          InstallationManifestsCompanion(
            status: const Value('cancelled'),
            updatedAt: Value(now),
          ),
        );
        final model = await (_db.select(
          _db.models,
        )..where((m) => m.id.equals(modelId))).getSingleOrNull();
        if (model != null && !model.isInstalled) {
          await (_db.update(_db.models)..where((m) => m.id.equals(modelId)))
              .write(const ModelsCompanion(isInstalled: Value(false)));
        }
      });
    });
  }

  /// Verifies the first 4 bytes match the GGUF magic header (`"GGUF"` = 0x47 0x47 0x55 0x46).
  Future<bool> hasValidGgufHeader(File file) async {
    if (!await file.exists()) return false;
    final raf = await file.open();
    try {
      final header = await raf.read(4);
      if (header.length < 4) return false;
      return header[0] == 0x47 &&
          header[1] == 0x47 &&
          header[2] == 0x55 &&
          header[3] == 0x46;
    } finally {
      await raf.close();
    }
  }

  /// Computes lowercase hex SHA-256 of [file] using streaming IO.
  Future<String> computeSha256(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString().toLowerCase();
  }

  /// Validates a downloaded file against expected size, GGUF header, and SHA-256.
  Future<int> validateFile({
    required File file,
    required String filename,
    required int expectedBytes,
    String? expectedSha256,
  }) async {
    if (!await file.exists()) {
      throw ModelValidationException('Temporary file missing: $filename');
    }

    final size = await file.length();
    if (expectedBytes > 0 && size != expectedBytes) {
      throw ModelValidationException(
        'Incomplete file size ($size of $expectedBytes bytes).',
      );
    }

    if (filename.toLowerCase().endsWith('.gguf')) {
      final validHeader = await hasValidGgufHeader(file);
      if (!validHeader) {
        throw ModelValidationException(
          'Invalid GGUF header in $filename. The file may be corrupted.',
        );
      }
    }

    if (expectedSha256 != null && expectedSha256.trim().isNotEmpty) {
      final actual = await computeSha256(file);
      final expected = expectedSha256.trim().toLowerCase();
      if (actual != expected) {
        throw ModelValidationException(
          'SHA-256 checksum mismatch for $filename. Expected $expected, got $actual.',
        );
      }
    }
    return size;
  }

  /// Validates, stages, safely replaces, and registers a completed download
  /// record. Serialized per `modelId` so concurrent shards cannot race.
  Future<void> installDownloadedFile(Download record) async {
    await _withModelLock(record.modelId, () => _installLocked(record));
  }

  Future<void> _installLocked(Download record) async {
    final tempFile = File(record.temporaryPath);
    final size = await validateFile(
      file: tempFile,
      filename: record.filename,
      expectedBytes: record.totalBytes,
      expectedSha256: record.expectedSha256,
    );

    final approvedDir = await _storage.modelDirFor(record.modelId);
    final safeTargetPath = _storage.resolveSafeChildPath(
      approvedDir,
      p.basename(record.finalPath),
    );
    final targetFile = File(safeTargetPath);
    final stagingFile = File('$safeTargetPath.staging');
    final backupFile = File('$safeTargetPath.bak');

    if (await stagingFile.exists()) {
      await stagingFile.delete();
    }

    // 1. Copy validated temp file into staging path (preserves temp & target).
    await tempFile.copy(stagingFile.path);
    final stagedSize = await stagingFile.length();
    if (stagedSize != size) {
      await stagingFile.delete();
      throw ModelValidationException(
        'Staging verification failed for ${record.filename}.',
      );
    }

    final hadExistingTarget = await targetFile.exists();
    var movedBackup = false;
    var committedFile = false;

    try {
      // 2. Preserve any previously installed valid file as .bak.
      if (hadExistingTarget) {
        if (await backupFile.exists()) await backupFile.delete();
        await targetFile.rename(backupFile.path);
        movedBackup = true;
      }

      // 3. Commit staged file into final path.
      await stagingFile.rename(targetFile.path);
      committedFile = true;

      final isProjector =
          record.fileType == 'mmproj' ||
          record.filename.toLowerCase().contains('mmproj');
      final now = DateTime.now();

      var finalIsInstalled = false;
      var finalTotalBytes = size;
      var finalFilesSummary = <String>[];

      // 4. Transactionally update ModelFiles, InstallationManifests, and Models.
      await _db.transaction(() async {
        final existingModel = await (_db.select(
          _db.models,
        )..where((m) => m.id.equals(record.modelId))).getSingleOrNull();

        if (existingModel == null) {
          await _db
              .into(_db.models)
              .insert(
                ModelsCompanion.insert(
                  id: record.modelId,
                  repositoryId: record.repositoryId,
                  modelName: record.modelName,
                  publisher: record.publisher.isEmpty
                      ? record.repositoryId.split('/').first
                      : record.publisher,
                  quantization: record.quantization,
                  modelType: Value(record.modelType),
                  localModelPath: isProjector ? '' : targetFile.path,
                  revision: Value(record.revision),
                  fileSize: Value(size),
                  hasVisionProjector: Value(isProjector),
                  installedAt: Value(now),
                  isInstalled: const Value(false),
                ),
              );
        }

        await _db
            .into(_db.modelFiles)
            .insertOnConflictUpdate(
              ModelFilesCompanion.insert(
                id: '${record.modelId}::${record.filename}',
                modelId: record.modelId,
                filename: record.filename,
                filePath: targetFile.path,
                fileType: isProjector ? 'mmproj' : record.fileType,
                fileSize: Value(size),
                checksum: Value(record.expectedSha256),
                downloadStatus: const Value('completed'),
              ),
            );

        // Update or insert the persisted manifest entry for this file.
        final manifestId = '${record.modelId}::${record.filename}';
        final existingManifest = await (_db.select(
          _db.installationManifests,
        )..where((m) => m.id.equals(manifestId))).getSingleOrNull();
        if (existingManifest != null) {
          await (_db.update(
            _db.installationManifests,
          )..where((m) => m.id.equals(manifestId))).write(
            InstallationManifestsCompanion(
              status: const Value('installed'),
              expectedSize: Value(
                existingManifest.expectedSize > 0
                    ? existingManifest.expectedSize
                    : size,
              ),
              updatedAt: Value(now),
            ),
          );
        }

        final allFiles =
            await (_db.select(
                _db.modelFiles,
              )..where((f) => f.modelId.equals(record.modelId))).get()
              ..sort((a, b) => a.filename.compareTo(b.filename));

        final completedFiles = allFiles
            .where((f) => f.downloadStatus == 'completed')
            .toList(growable: false);
        final primaryFiles = completedFiles
            .where((f) => f.fileType != 'mmproj')
            .toList(growable: false);
        final hasProjector = completedFiles.any((f) => f.fileType == 'mmproj');

        // Accurate total size summed strictly from ModelFiles rows (never double-counted).
        finalTotalBytes = completedFiles.fold<int>(
          0,
          (sum, f) => sum + f.fileSize,
        );
        finalFilesSummary = completedFiles
            .map((f) => f.filename)
            .toList(growable: false);

        // Validate completion strictly against persisted manifest rows.
        final manifestRows = await (_db.select(
          _db.installationManifests,
        )..where((m) => m.modelId.equals(record.modelId))).get();
        final requiredManifestRows = manifestRows
            .where((m) => m.isRequired)
            .toList(growable: false);

        final bool allRequiredInstalled;
        if (requiredManifestRows.isNotEmpty) {
          final completedNames = primaryFiles.map((f) => f.filename).toSet();
          allRequiredInstalled = requiredManifestRows.every(
            (req) =>
                req.status == 'installed' &&
                req.revision == record.revision &&
                completedNames.contains(req.filename),
          );
        } else {
          // Legacy fallback when no manifest was registered (e.g. unit test).
          allRequiredInstalled = primaryFiles.isNotEmpty;
        }

        final primaryPath = primaryFiles.isNotEmpty
            ? primaryFiles.first.filePath
            : '';
        finalIsInstalled = allRequiredInstalled && primaryPath.isNotEmpty;

        await (_db.update(
          _db.models,
        )..where((m) => m.id.equals(record.modelId))).write(
          ModelsCompanion(
            localModelPath: Value(primaryPath),
            revision: Value(record.revision),
            fileSize: Value(finalTotalBytes),
            hasVisionProjector: Value(hasProjector),
            isInstalled: Value(finalIsInstalled),
            installedAt: Value(existingModel?.installedAt ?? now),
          ),
        );
      });

      // 5. Transaction succeeded — remove backup and temp file safely.
      if (movedBackup && await backupFile.exists()) {
        await backupFile.delete();
      }
      if (await tempFile.exists()) {
        await tempFile.delete();
      }

      // 6. Atomically update metadata.json.
      final metaFile = File(p.join(approvedDir.path, 'metadata.json'));
      final metaTmp = File('${metaFile.path}.tmp');
      final meta = {
        'modelId': record.modelId,
        'repositoryId': record.repositoryId,
        'revision': record.revision,
        'quantization': record.quantization,
        'isInstalled': finalIsInstalled,
        'totalBytes': finalTotalBytes,
        'files': finalFilesSummary,
        'updatedAt': now.toIso8601String(),
      };
      await metaTmp.writeAsString(
        const JsonEncoder.withIndent('  ').convert(meta),
      );
      await metaTmp.rename(metaFile.path);

      AppLogger.instance.info(
        'Install',
        'Installed ${record.filename} for ${record.modelId} (complete=$finalIsInstalled)',
      );
    } catch (e) {
      // Roll back target file if DB commit or move failed.
      if (committedFile && await targetFile.exists()) {
        try {
          await targetFile.delete();
        } catch (_) {}
      }
      if (movedBackup && await backupFile.exists()) {
        try {
          await backupFile.rename(targetFile.path);
        } catch (_) {}
      }
      if (await stagingFile.exists()) {
        try {
          await stagingFile.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }
}
