import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('schemaVersion is 3 and creates expected indexes', () async {
    expect(db.schemaVersion, 3);
    // Trigger creation.
    await db.getInferenceSettings();

    final rows = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'",
        )
        .get();
    final names = rows.map((r) => r.read<String>('name')).toSet();

    expect(
      names,
      containsAll([
        'idx_models_repo',
        'idx_model_files_model',
        'idx_messages_conv_created',
        'idx_attachments_msg',
        'idx_downloads_status',
        'idx_downloads_model',
        'idx_manifest_model',
      ]),
    );
  });

  test(
    'recoverOnStartup is idempotent and clears invalid installed flags',
    () async {
      final now = DateTime.now();
      await db
          .into(db.models)
          .insert(
            ModelsCompanion.insert(
              id: 'broken_model',
              repositoryId: 'owner/repo',
              modelName: 'Broken',
              publisher: 'owner',
              localModelPath: '',
              quantization: 'Q4_K_M',
              isInstalled: const Value(true),
              isLoaded: const Value(true),
            ),
          );
      await db
          .into(db.downloads)
          .insert(
            DownloadsCompanion.insert(
              id: 'dl1',
              repositoryId: 'owner/repo',
              modelId: 'm1',
              modelName: 'Model 1',
              filename: 'm1.gguf',
              downloadUrl:
                  'https://huggingface.co/owner/repo/resolve/main/m1.gguf',
              temporaryPath: '/tmp/m1.part',
              finalPath: '/models/m1.gguf',
              status: const Value('installing'),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db
          .into(db.downloads)
          .insert(
            DownloadsCompanion.insert(
              id: 'dl2',
              repositoryId: 'owner/repo',
              modelId: 'm2',
              modelName: 'Model 2',
              filename: 'm2.gguf',
              downloadUrl:
                  'https://huggingface.co/owner/repo/resolve/main/m2.gguf',
              temporaryPath: '/tmp/m2.part',
              finalPath: '/models/m2.gguf',
              status: const Value('cancelled'),
              createdAt: now,
              updatedAt: now,
            ),
          );

      await db.recoverOnStartup();
      await db.recoverOnStartup(); // idempotent second pass

      final model = await (db.select(
        db.models,
      )..where((m) => m.id.equals('broken_model'))).getSingle();
      expect(model.isLoaded, isFalse);
      expect(model.isInstalled, isFalse);

      final dls = await db.getAllDownloads();
      expect(dls.length, 1);
      expect(dls.first.id, 'dl1');
      expect(dls.first.status, 'paused');
    },
  );
}
