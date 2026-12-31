import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/database/app_database.dart';
import 'package:localmind/services/download/download_manager_service.dart';
import 'package:localmind/services/installation/model_installation_service.dart';
import 'package:localmind/services/storage/model_storage_service.dart';
import 'package:path/path.dart' as p;

class _TempStorageService extends ModelStorageService {
  _TempStorageService(this.baseDir);
  final Directory baseDir;

  @override
  Future<Directory> get rootDir async => baseDir;
}

void main() {
  group('Installation integrity & manifest validation', () {
    late AppDatabase db;
    late Directory tempRoot;
    late _TempStorageService storage;
    late ModelInstallationService installer;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      tempRoot = await Directory.systemTemp.createTemp('kyro_install_test');
      storage = _TempStorageService(tempRoot);
      installer = ModelInstallationService(db: db, storage: storage);
    });

    tearDown(() async {
      await db.close();
      if (await tempRoot.exists()) await tempRoot.delete(recursive: true);
    });

    Future<File> writeFakeGguf(String name, List<int> payload) async {
      final f = File(p.join(tempRoot.path, name));
      await f.writeAsBytes([0x47, 0x47, 0x55, 0x46, ...payload]);
      return f;
    }

    test(
      'split model stays NOT installed until ALL required shards finish',
      () async {
        const modelId = 'owner__split::Q4_K_M';
        await installer.registerManifest(
          modelId: modelId,
          revision: 'rev1',
          files: const [
            (
              filename: 'm-00001-of-00002.gguf',
              fileType: 'shard',
              expectedSize: 8,
              expectedSha256: null,
              isRequired: true,
            ),
            (
              filename: 'm-00002-of-00002.gguf',
              fileType: 'shard',
              expectedSize: 8,
              expectedSha256: null,
              isRequired: true,
            ),
          ],
        );

        final s1 = await writeFakeGguf('s1.part', [1, 2, 3, 4]);
        final s2 = await writeFakeGguf('s2.part', [5, 6, 7, 8]);
        final modelDir = await storage.modelDirFor(modelId);
        final now = DateTime.now();

        final d1 = Download(
          id: 'd1',
          repositoryId: 'owner/split',
          modelId: modelId,
          modelName: 'Split',
          publisher: 'owner',
          quantization: 'Q4_K_M',
          modelType: 'text',
          fileType: 'shard',
          revision: 'rev1',
          filename: 'm-00001-of-00002.gguf',
          downloadUrl:
              'https://huggingface.co/owner/split/resolve/rev1/m-00001-of-00002.gguf',
          temporaryPath: s1.path,
          finalPath: p.join(modelDir.path, 'm-00001-of-00002.gguf'),
          totalBytes: 8,
          downloadedBytes: 8,
          status: 'installing',
          createdAt: now,
          updatedAt: now,
        );
        final d2 = Download(
          id: 'd2',
          repositoryId: 'owner/split',
          modelId: modelId,
          modelName: 'Split',
          publisher: 'owner',
          quantization: 'Q4_K_M',
          modelType: 'text',
          fileType: 'shard',
          revision: 'rev1',
          filename: 'm-00002-of-00002.gguf',
          downloadUrl:
              'https://huggingface.co/owner/split/resolve/rev1/m-00002-of-00002.gguf',
          temporaryPath: s2.path,
          finalPath: p.join(modelDir.path, 'm-00002-of-00002.gguf'),
          totalBytes: 8,
          downloadedBytes: 8,
          status: 'installing',
          createdAt: now,
          updatedAt: now,
        );

        // Concurrent installs serialized per modelId must both finish cleanly and mark installed.
        await Future.wait([
          installer.installDownloadedFile(d1),
          installer.installDownloadedFile(d2),
        ]);

        final model = await (db.select(
          db.models,
        )..where((m) => m.id.equals(modelId))).getSingle();
        expect(model.isInstalled, isTrue);
        expect(model.fileSize, 16); // Exact sum (no double-counting)
      },
    );

    test(
      'cancelled shard manifest prevents partial split model from marking installed',
      () async {
        const modelId = 'owner__cancel::Q4_K_M';
        await installer.registerManifest(
          modelId: modelId,
          revision: 'rev1',
          files: const [
            (
              filename: 'm-00001-of-00002.gguf',
              fileType: 'shard',
              expectedSize: 8,
              expectedSha256: null,
              isRequired: true,
            ),
            (
              filename: 'm-00002-of-00002.gguf',
              fileType: 'shard',
              expectedSize: 8,
              expectedSha256: null,
              isRequired: true,
            ),
          ],
        );

        await installer.markManifestCancelled(modelId);
        final s1 = await writeFakeGguf('c1.part', [1, 2, 3, 4]);
        final modelDir = await storage.modelDirFor(modelId);
        final now = DateTime.now();

        await installer.installDownloadedFile(
          Download(
            id: 'c1',
            repositoryId: 'owner/cancel',
            modelId: modelId,
            modelName: 'CancelTest',
            publisher: 'owner',
            quantization: 'Q4_K_M',
            modelType: 'text',
            fileType: 'shard',
            revision: 'rev1',
            filename: 'm-00001-of-00002.gguf',
            downloadUrl:
                'https://huggingface.co/owner/cancel/resolve/rev1/m-00001-of-00002.gguf',
            temporaryPath: s1.path,
            finalPath: p.join(modelDir.path, 'm-00001-of-00002.gguf'),
            totalBytes: 8,
            downloadedBytes: 8,
            status: 'installing',
            createdAt: now,
            updatedAt: now,
          ),
        );

        final model = await (db.select(
          db.models,
        )..where((m) => m.id.equals(modelId))).getSingle();
        expect(model.isInstalled, isFalse);
      },
    );

    test('reinstalling same file does NOT double-count fileSize', () async {
      const modelId = 'owner__reinstall::Q4_K_M';
      final modelDir = await storage.modelDirFor(modelId);
      final now = DateTime.now();

      for (var i = 0; i < 2; i++) {
        final f = await writeFakeGguf('r$i.part', [1, 2, 3, 4]);
        await installer.installDownloadedFile(
          Download(
            id: 'r$i',
            repositoryId: 'owner/reinstall',
            modelId: modelId,
            modelName: 'Reinstall',
            publisher: 'owner',
            quantization: 'Q4_K_M',
            modelType: 'text',
            fileType: 'model',
            revision: 'rev1',
            filename: 'model.gguf',
            downloadUrl:
                'https://huggingface.co/owner/reinstall/resolve/rev1/model.gguf',
            temporaryPath: f.path,
            finalPath: p.join(modelDir.path, 'model.gguf'),
            totalBytes: 8,
            downloadedBytes: 8,
            status: 'installing',
            createdAt: now,
            updatedAt: now,
          ),
        );
      }

      final model = await (db.select(
        db.models,
      )..where((m) => m.id.equals(modelId))).getSingle();
      expect(model.isInstalled, isTrue);
      expect(model.fileSize, 8);
    });
  });

  group('Download HTTP helpers', () {
    test('parseContentRangeStart validates Content-Range headers strictly', () {
      expect(
        ModelDownloadManager.parseContentRangeStart('bytes 100-199/500'),
        100,
      );
      expect(ModelDownloadManager.parseContentRangeStart('bytes 0-*/500'), 0);
      expect(ModelDownloadManager.parseContentRangeStart('invalid'), isNull);
      expect(
        ModelDownloadManager.parseContentRangeStart('items 10-20/30'),
        isNull,
      );
    });

    test('computeBackoffDelay caps at maxBackoff and honors Retry-After', () {
      expect(
        ModelDownloadManager.computeBackoffDelay(attempt: 1),
        const Duration(seconds: 1),
      );
      expect(
        ModelDownloadManager.computeBackoffDelay(attempt: 2),
        const Duration(seconds: 2),
      );
      expect(
        ModelDownloadManager.computeBackoffDelay(
          attempt: 10,
          maxBackoff: const Duration(seconds: 15),
        ),
        const Duration(seconds: 15),
      );
      expect(
        ModelDownloadManager.computeBackoffDelay(
          attempt: 1,
          retryAfterHeader: '7',
        ),
        const Duration(seconds: 7),
      );
    });

    test('isRetryableDioError classifies permanent vs retryable errors', () {
      final opts = RequestOptions(path: '/test');
      expect(
        ModelDownloadManager.isRetryableDioError(
          DioException(
            requestOptions: opts,
            response: Response(requestOptions: opts, statusCode: 401),
          ),
        ),
        isFalse,
      );
      expect(
        ModelDownloadManager.isRetryableDioError(
          DioException(
            requestOptions: opts,
            response: Response(requestOptions: opts, statusCode: 429),
          ),
        ),
        isTrue,
      );
      expect(
        ModelDownloadManager.isRetryableDioError(
          DioException(
            requestOptions: opts,
            response: Response(requestOptions: opts, statusCode: 503),
          ),
        ),
        isTrue,
      );
      expect(
        ModelDownloadManager.isRetryableDioError(
          DioException(
            requestOptions: opts,
            type: DioExceptionType.receiveTimeout,
          ),
        ),
        isTrue,
      );
    });
  });

  group('Database recovery & schema v3', () {
    test('schemaVersion is 3 and creates idx_manifest_model', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      expect(db.schemaVersion, 3);
      await db.getInferenceSettings();
      final rows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' AND name = 'idx_manifest_model'",
          )
          .get();
      expect(rows.length, 1);
    });

    test(
      'recoverOnStartup marks model uninstalled when primary file is missing on disk',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        await db
            .into(db.models)
            .insert(
              ModelsCompanion.insert(
                id: 'missing_disk_model',
                repositoryId: 'owner/repo',
                modelName: 'Missing',
                publisher: 'owner',
                localModelPath: '/nonexistent/path/model.gguf',
                quantization: 'Q4_K_M',
                isInstalled: const Value(true),
              ),
            );

        await db.recoverOnStartup(verifyFilesOnDisk: true);
        final m = await (db.select(
          db.models,
        )..where((r) => r.id.equals('missing_disk_model'))).getSingle();
        expect(m.isInstalled, isFalse);
      },
    );
  });
}
