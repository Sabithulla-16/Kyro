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

/// Validates downloaded GGUF files, computes SHA-256 checksums, atomically moves
/// files into their permanent model directory, and registers installed models.
class ModelInstallationService {
  ModelInstallationService({
    required AppDatabase db,
    required ModelStorageService storage,
  }) : _db = db,
       _storage = storage;

  final AppDatabase _db;
  final ModelStorageService _storage;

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

  /// Validates and atomically installs a completed download record.
  Future<void> installDownloadedFile(Download record) async {
    final tempFile = File(record.temporaryPath);
    if (!await tempFile.exists()) {
      throw ModelValidationException(
        'Temporary file missing: ${record.filename}',
      );
    }

    final size = await tempFile.length();
    if (record.totalBytes > 0 && size != record.totalBytes) {
      throw ModelValidationException(
        'Incomplete file size ($size of ${record.totalBytes} bytes).',
      );
    }

    if (record.filename.toLowerCase().endsWith('.gguf')) {
      final validHeader = await hasValidGgufHeader(tempFile);
      if (!validHeader) {
        throw ModelValidationException(
          'Invalid GGUF header in ${record.filename}. The file may be corrupted.',
        );
      }
    }

    if (record.expectedSha256 != null && record.expectedSha256!.isNotEmpty) {
      final actual = await computeSha256(tempFile);
      final expected = record.expectedSha256!.trim().toLowerCase();
      if (actual != expected) {
        throw ModelValidationException(
          'SHA-256 checksum mismatch for ${record.filename}. Expected $expected, got $actual.',
        );
      }
    }

    // Ensure targetFile resolves strictly inside the approved model directory.
    final approvedDir = await _storage.modelDirFor(record.modelId);
    final safeTargetPath = _storage.resolveSafeChildPath(
      approvedDir,
      p.basename(record.finalPath),
    );
    final targetFile = File(safeTargetPath);
    if (!await targetFile.parent.exists()) {
      await targetFile.parent.create(recursive: true);
    }

    // Atomic move (with copy+delete fallback if across mount points).
    try {
      if (await targetFile.exists()) await targetFile.delete();
      await tempFile.rename(targetFile.path);
    } on FileSystemException {
      await tempFile.copy(targetFile.path);
      await tempFile.delete();
    }

    final isProjector =
        record.fileType == 'mmproj' ||
        record.filename.toLowerCase().contains('mmproj');

    // Treat split GGUF + projector as one logical installation: only mark the
    // model `isInstalled = true` when every required download row for this
    // `modelId` has completed (or is the current record being finalized).
    final allModelDownloads = await (_db.select(
      _db.downloads,
    )..where((d) => d.modelId.equals(record.modelId))).get();
    final allFilesCompleted = allModelDownloads.every(
      (d) =>
          d.id == record.id ||
          d.status == 'completed' ||
          d.status == 'cancelled',
    );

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
                installedAt: Value(DateTime.now()),
                isInstalled: Value(allFilesCompleted && !isProjector),
              ),
            );
      } else {
        final hasPrimaryPath =
            !isProjector || existingModel.localModelPath.isNotEmpty;
        final newSize = existingModel.fileSize + size;
        await (_db.update(
          _db.models,
        )..where((m) => m.id.equals(record.modelId))).write(
          ModelsCompanion(
            localModelPath: Value(
              isProjector || existingModel.localModelPath.isNotEmpty
                  ? existingModel.localModelPath
                  : targetFile.path,
            ),
            fileSize: Value(newSize),
            hasVisionProjector: Value(
              existingModel.hasVisionProjector || isProjector,
            ),
            isInstalled: Value(allFilesCompleted && hasPrimaryPath),
            installedAt: Value(existingModel.installedAt ?? DateTime.now()),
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
    });

    // Write human-readable metadata.json next to model files.
    final modelDir = await _storage.modelDirFor(record.modelId);
    final metaFile = File(p.join(modelDir.path, 'metadata.json'));
    final meta = {
      'modelId': record.modelId,
      'repositoryId': record.repositoryId,
      'revision': record.revision,
      'quantization': record.quantization,
      'installedAt': DateTime.now().toIso8601String(),
    };
    await metaFile.writeAsString(
      const JsonEncoder.withIndent('  ').convert(meta),
    );

    AppLogger.instance.info(
      'Install',
      'Installed ${record.filename} for ${record.modelId}',
    );
  }
}
