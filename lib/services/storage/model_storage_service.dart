import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

@immutable
class StorageBreakdown {
  const StorageBreakdown({
    required this.modelsBytes,
    required this.projectorsBytes,
    required this.tempDownloadsBytes,
    required this.attachmentsBytes,
    required this.databaseBytes,
    required this.cacheBytes,
  });

  final int modelsBytes;
  final int projectorsBytes;
  final int tempDownloadsBytes;
  final int attachmentsBytes;
  final int databaseBytes;
  final int cacheBytes;

  int get totalBytes =>
      modelsBytes +
      projectorsBytes +
      tempDownloadsBytes +
      attachmentsBytes +
      databaseBytes +
      cacheBytes;
}

/// Manages LocalMind's application-private directory layout (`docs/SPECS.md` §10).
class ModelStorageService {
  Future<Directory> get rootDir async {
    final support = await getApplicationSupportDirectory();
    final dir = Directory(p.join(support.path, 'LocalMind'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<Directory> get modelsDir async => _ensureSub('models');
  Future<Directory> get tempDownloadsDir async =>
      _ensureSub(p.join('downloads', 'temporary'));
  Future<Directory> get attachmentsDir async => _ensureSub('attachments');
  Future<Directory> get cacheDir async => _ensureSub('cache');

  Future<Directory> get databaseDir async {
    final support = await getApplicationSupportDirectory();
    final dir = Directory(p.join(support.path, 'database'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Safely resolves [childName] strictly within [root], rejecting path
  /// traversal (`..`), absolute paths, or separator injection.
  String resolveSafeChildPath(Directory root, String childName) {
    final cleanName = p.basename(childName).trim();
    if (cleanName.isEmpty ||
        cleanName == '.' ||
        cleanName == '..' ||
        childName.contains('\u0000') ||
        childName.contains('..') ||
        childName.contains('/') ||
        childName.contains('\\')) {
      throw ArgumentError.value(
        childName,
        'childName',
        'Invalid or unsafe filename',
      );
    }
    final rootCanonical = p.normalize(root.absolute.path);
    final candidate = p.normalize(p.join(rootCanonical, cleanName));
    if (!p.isWithin(rootCanonical, candidate)) {
      throw ArgumentError.value(
        childName,
        'childName',
        'Resolved path escapes approved storage directory',
      );
    }
    return candidate;
  }

  Future<Directory> modelDirFor(String modelId) async {
    final base = await modelsDir;
    final safeId = modelId.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final dir = Directory(p.join(base.path, safeId));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<Directory> _ensureSub(String relative) async {
    final root = await rootDir;
    final dir = Directory(p.join(root.path, relative));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<StorageBreakdown> calculateBreakdown() async {
    final models = await modelsDir;
    int modelBytes = 0;
    int projectorBytes = 0;

    if (await models.exists()) {
      await for (final entity in models.list(recursive: true)) {
        if (entity is File) {
          final len = await entity.length();
          if (p.basename(entity.path).toLowerCase().contains('mmproj')) {
            projectorBytes += len;
          } else {
            modelBytes += len;
          }
        }
      }
    }

    final tempBytes = await _directorySize(await tempDownloadsDir);
    final attachBytes = await _directorySize(await attachmentsDir);
    final dbBytes = await _directorySize(await databaseDir);
    final cacheBytes = await _directorySize(await cacheDir);

    return StorageBreakdown(
      modelsBytes: modelBytes,
      projectorsBytes: projectorBytes,
      tempDownloadsBytes: tempBytes,
      attachmentsBytes: attachBytes,
      databaseBytes: dbBytes,
      cacheBytes: cacheBytes,
    );
  }

  Future<int> _directorySize(Directory dir) async {
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }

  Future<int> clearTemporaryDownloads() async =>
      _clearDirectory(await tempDownloadsDir);

  Future<int> clearCache() async => _clearDirectory(await cacheDir);

  Future<int> deleteModelFolder(String modelId) async {
    final dir = await modelDirFor(modelId);
    if (!await dir.exists()) return 0;
    final size = await _directorySize(dir);
    await dir.delete(recursive: true);
    return size;
  }

  Future<int> _clearDirectory(Directory dir) async {
    if (!await dir.exists()) return 0;
    final freed = await _directorySize(dir);
    await for (final entity in dir.list()) {
      await entity.delete(recursive: true);
    }
    return freed;
  }

  /// Copies a picked attachment into app-private `attachmentsDir` so it
  /// survives OS cache cleanups and can be deleted cleanly with its chat.
  Future<File> copyAttachmentFile(File source, {String? preferredName}) async {
    final dir = await attachmentsDir;
    final rawName = (preferredName ?? p.basename(source.path)).replaceAll(
      RegExp(r'[^a-zA-Z0-9._-]'),
      '_',
    );
    final stamp = DateTime.now().microsecondsSinceEpoch;
    var candidate = File(p.join(dir.path, '${stamp}_$rawName'));
    var counter = 0;
    while (await candidate.exists()) {
      counter++;
      candidate = File(p.join(dir.path, '${stamp}_${counter}_$rawName'));
    }
    return source.copy(candidate.path);
  }

  /// Safely deletes a list of attachment files from disk.
  Future<void> deleteFiles(Iterable<String> paths) async {
    for (final filePath in paths) {
      try {
        final f = File(filePath);
        if (await f.exists()) {
          await f.delete();
        }
      } catch (_) {
        // Ignore already-deleted or unreadable files.
      }
    }
  }
}
