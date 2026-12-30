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

  test(
    'initializes global inference settings and persists app settings',
    () async {
      final inf = await db.getInferenceSettings();
      expect(inf.id, 'global');
      expect(inf.contextLength, 4096);

      await db.setSetting('theme_mode', 'light');
      expect(await db.getSetting('theme_mode'), 'light');
    },
  );

  test(
    'recoverOnStartup resets loaded models and in-flight downloads',
    () async {
      await db
          .into(db.models)
          .insert(
            ModelsCompanion.insert(
              id: 'm1',
              repositoryId: 'owner/repo',
              modelName: 'Test Model',
              publisher: 'owner',
              localModelPath: '/tmp/model.gguf',
              quantization: 'Q4_K_M',
              isInstalled: const Value(true),
              isLoaded: const Value(true),
            ),
          );

      final now = DateTime.now();
      await db
          .into(db.downloads)
          .insert(
            DownloadsCompanion.insert(
              id: 'd1',
              repositoryId: 'owner/repo',
              modelId: 'm1',
              modelName: 'Test Model',
              filename: 'model.gguf',
              downloadUrl:
                  'https://huggingface.co/owner/repo/resolve/abc/model.gguf',
              temporaryPath: '/tmp/model.part',
              finalPath: '/tmp/model.gguf',
              status: const Value('downloading'),
              createdAt: now,
              updatedAt: now,
            ),
          );

      await db.recoverOnStartup();

      final m = await (db.select(
        db.models,
      )..where((t) => t.id.equals('m1'))).getSingle();
      final d = await (db.select(
        db.downloads,
      )..where((t) => t.id.equals('d1'))).getSingle();

      expect(m.isLoaded, isFalse);
      expect(d.status, 'paused');
    },
  );
}
