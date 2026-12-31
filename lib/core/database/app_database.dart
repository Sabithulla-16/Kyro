import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Spec §6: `models` table
class Models extends Table {
  TextColumn get id => text()();
  TextColumn get repositoryId => text()();
  TextColumn get modelName => text()();
  TextColumn get publisher => text()();
  TextColumn get architecture =>
      text().withDefault(const Constant('unknown'))();
  TextColumn get parameterCount =>
      text().withDefault(const Constant('Unknown'))();
  TextColumn get modelType => text().withDefault(const Constant('text'))();
  TextColumn get localModelPath => text()();
  TextColumn get quantization => text()();
  TextColumn get revision => text().withDefault(const Constant('main'))();
  TextColumn get licence => text().withDefault(const Constant('Unknown'))();
  TextColumn get chatTemplate => text().nullable()();
  IntColumn get fileSize => integer().withDefault(const Constant(0))();
  BoolColumn get hasVisionProjector =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get installedAt => dateTime().nullable()();
  DateTimeColumn get lastUsedAt => dateTime().nullable()();
  BoolColumn get isInstalled => boolean().withDefault(const Constant(false))();
  BoolColumn get isLoaded => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Spec §6: `model_files` table (supports split GGUF shards + mmproj projector)
class ModelFiles extends Table {
  TextColumn get id => text()();
  TextColumn get modelId =>
      text().references(Models, #id, onDelete: KeyAction.cascade)();
  TextColumn get filename => text()();
  TextColumn get filePath => text()();
  TextColumn get fileType => text()(); // 'model', 'shard', 'mmproj', 'metadata'
  IntColumn get fileSize => integer().withDefault(const Constant(0))();
  TextColumn get checksum => text().nullable()();
  TextColumn get downloadStatus =>
      text().withDefault(const Constant('pending'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Spec §6: `conversations` table
class Conversations extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get activeModelId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Spec §6: `messages` table
class Messages extends Table {
  TextColumn get id => text()();
  TextColumn get conversationId =>
      text().references(Conversations, #id, onDelete: KeyAction.cascade)();
  TextColumn get role => text()(); // 'user', 'assistant', 'system'
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get generationDurationMs =>
      integer().withDefault(const Constant(0))();
  IntColumn get tokenCount => integer().withDefault(const Constant(0))();
  TextColumn get modelName => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Spec §6: `attachments` table
class Attachments extends Table {
  TextColumn get id => text()();
  TextColumn get messageId =>
      text().references(Messages, #id, onDelete: KeyAction.cascade)();
  TextColumn get filePath => text()();
  TextColumn get filename => text()();
  TextColumn get mimeType => text()();
  IntColumn get fileSize => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Spec §6: `downloads` table (with pinned revision & LFS SHA-256)
class Downloads extends Table {
  TextColumn get id => text()();
  TextColumn get repositoryId => text()();
  TextColumn get modelId => text()();
  TextColumn get modelName => text()();
  TextColumn get publisher => text().withDefault(const Constant(''))();
  TextColumn get quantization => text().withDefault(const Constant(''))();
  TextColumn get modelType => text().withDefault(const Constant('text'))();
  TextColumn get fileType => text().withDefault(const Constant('model'))();
  TextColumn get revision => text().withDefault(const Constant('main'))();
  TextColumn get filename => text()();
  TextColumn get downloadUrl => text()();
  TextColumn get expectedSha256 => text().nullable()();
  TextColumn get temporaryPath => text()();
  TextColumn get finalPath => text()();
  IntColumn get totalBytes => integer().withDefault(const Constant(0))();
  IntColumn get downloadedBytes => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('queued'))();
  // queued | downloading | paused | verifying | installing | completed | failed | cancelled
  TextColumn get errorMessage => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Spec §6: `app_settings` table
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Spec §6: `inference_settings` table
class InferenceSettings extends Table {
  TextColumn get id => text()();
  TextColumn get modelId => text().nullable()(); // null = global default
  IntColumn get cpuThreads =>
      integer().withDefault(const Constant(0))(); // 0 = auto
  IntColumn get contextLength => integer().withDefault(const Constant(4096))();
  RealColumn get temperature => real().withDefault(const Constant(0.7))();
  RealColumn get topP => real().withDefault(const Constant(0.9))();
  IntColumn get topK => integer().withDefault(const Constant(40))();
  IntColumn get maxTokens => integer().withDefault(const Constant(1024))();
  RealColumn get repetitionPenalty => real().withDefault(const Constant(1.1))();
  BoolColumn get gpuEnabled => boolean().withDefault(const Constant(false))();
  TextColumn get performancePreset =>
      text().withDefault(const Constant('balanced'))();
  BoolColumn get keepModelLoaded =>
      boolean().withDefault(const Constant(true))();
  IntColumn get autoUnloadMinutes =>
      integer().withDefault(const Constant(15))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Persisted manifest of every expected file in a model installation group
/// (all required shards + optional projector). Validation runs against this
/// table rather than remaining download rows so cancelling/deleting a download
/// can never let a partial split model be marked installed.
class InstallationManifests extends Table {
  TextColumn get id => text()();
  TextColumn get modelId => text()();
  TextColumn get revision => text().withDefault(const Constant('main'))();
  TextColumn get filename => text()();
  TextColumn get fileType => text().withDefault(const Constant('model'))();
  IntColumn get expectedSize => integer().withDefault(const Constant(0))();
  TextColumn get expectedSha256 => text().nullable()();
  BoolColumn get isRequired => boolean().withDefault(const Constant(true))();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  // pending | installed | cancelled | failed
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Models,
    ModelFiles,
    Conversations,
    Messages,
    Attachments,
    Downloads,
    AppSettings,
    InferenceSettings,
    InstallationManifests,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createIndexes();
      await into(
        inferenceSettings,
      ).insertOnConflictUpdate(InferenceSettingsCompanion.insert(id: 'global'));
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await _createIndexes();
      }
      if (from < 3) {
        await m.createTable(installationManifests);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_manifest_model ON installation_manifests (model_id)',
        );
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_models_repo ON models (repository_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_model_files_model ON model_files (model_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_messages_conv_created ON messages (conversation_id, created_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_attachments_msg ON attachments (message_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_downloads_status ON downloads (status)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_downloads_model ON downloads (model_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_manifest_model ON installation_manifests (model_id)',
    );
  }

  // ---- Startup recovery ----
  /// Idempotent startup recovery that never deletes recoverable user data.
  Future<void> recoverOnStartup({bool verifyFilesOnDisk = true}) async {
    await transaction(() async {
      // 1. Mark any models left as loaded after a crash as unloaded.
      await update(models).write(const ModelsCompanion(isLoaded: Value(false)));
      // 2. Mark any in-flight downloads as paused so user can resume safely.
      await (update(downloads)..where(
            (d) =>
                d.status.isIn(const ['downloading', 'verifying', 'installing']),
          ))
          .write(
            DownloadsCompanion(
              status: const Value('paused'),
              updatedAt: Value(DateTime.now()),
            ),
          );
      // 3. Remove any leftover cancelled download entries.
      await (delete(
        downloads,
      )..where((d) => d.status.equals('cancelled'))).go();
      // 4. Never treat a row with an empty primary model path as installed.
      await (update(models)..where(
            (m) => m.isInstalled.equals(true) & m.localModelPath.equals(''),
          ))
          .write(const ModelsCompanion(isInstalled: Value(false)));

      if (!verifyFilesOnDisk) return;

      // 5. Reconcile installed models against persisted manifests and disk files.
      final installedRows = await (select(
        models,
      )..where((m) => m.isInstalled.equals(true))).get();
      for (final model in installedRows) {
        final primaryExists = await File(model.localModelPath).exists();
        if (!primaryExists) {
          await (update(models)..where((m) => m.id.equals(model.id))).write(
            const ModelsCompanion(isInstalled: Value(false)),
          );
          continue;
        }

        final manifestRows = await (select(
          installationManifests,
        )..where((r) => r.modelId.equals(model.id))).get();
        final requiredRows = manifestRows.where((r) => r.isRequired).toList();
        if (requiredRows.isNotEmpty) {
          final files = await (select(
            modelFiles,
          )..where((f) => f.modelId.equals(model.id))).get();
          final fileByName = {for (final f in files) f.filename: f};
          var allPresent = true;
          for (final req in requiredRows) {
            final mf = fileByName[req.filename];
            if (req.status != 'installed' ||
                mf == null ||
                mf.downloadStatus != 'completed' ||
                !await File(mf.filePath).exists()) {
              allPresent = false;
              break;
            }
          }
          if (!allPresent) {
            await (update(models)..where((m) => m.id.equals(model.id))).write(
              const ModelsCompanion(isInstalled: Value(false)),
            );
          }
        }
      }
    });
  }

  // ---- App Settings ----
  Future<String?> getSetting(String key) async {
    final row = await (select(
      appSettings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) async {
    await into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(
        key: key,
        value: value,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Stream<Map<String, String>> watchAllSettings() {
    return select(
      appSettings,
    ).watch().map((rows) => {for (final r in rows) r.key: r.value});
  }

  // ---- Inference Settings ----
  Future<InferenceSetting> getInferenceSettings({String? modelId}) async {
    if (modelId != null) {
      final perModel = await (select(
        inferenceSettings,
      )..where((t) => t.modelId.equals(modelId))).getSingleOrNull();
      if (perModel != null) return perModel;
    }
    final global = await (select(
      inferenceSettings,
    )..where((t) => t.id.equals('global'))).getSingleOrNull();
    if (global != null) return global;
    await into(
      inferenceSettings,
    ).insertOnConflictUpdate(InferenceSettingsCompanion.insert(id: 'global'));
    return (select(
      inferenceSettings,
    )..where((t) => t.id.equals('global'))).getSingle();
  }

  Stream<InferenceSetting> watchGlobalInferenceSettings() {
    return (select(
      inferenceSettings,
    )..where((t) => t.id.equals('global'))).watchSingle();
  }

  Future<void> saveInferenceSettings(InferenceSettingsCompanion entry) async {
    await into(inferenceSettings).insertOnConflictUpdate(entry);
  }

  // ---- Installed Models ----
  Stream<List<Model>> watchInstalledModels() {
    return (select(models)
          ..where((m) => m.isInstalled.equals(true))
          ..orderBy([
            (m) => OrderingTerm.desc(m.isLoaded),
            (m) => OrderingTerm.desc(m.lastUsedAt),
            (m) => OrderingTerm.desc(m.installedAt),
          ]))
        .watch();
  }

  Future<List<ModelFile>> getFilesForModel(String modelId) {
    return (select(modelFiles)..where((f) => f.modelId.equals(modelId))).get();
  }

  Future<void> markModelLoaded(String? modelId) async {
    await transaction(() async {
      await update(models).write(const ModelsCompanion(isLoaded: Value(false)));
      if (modelId != null) {
        await (update(models)..where((m) => m.id.equals(modelId))).write(
          ModelsCompanion(
            isLoaded: const Value(true),
            lastUsedAt: Value(DateTime.now()),
          ),
        );
      }
    });
  }

  // ---- Conversations & Messages ----
  Stream<List<Conversation>> watchConversations({String query = ''}) {
    final q = query.trim().toLowerCase();
    return (select(conversations)..orderBy([
          (c) => OrderingTerm.desc(c.isPinned),
          (c) => OrderingTerm.desc(c.updatedAt),
        ]))
        .watch()
        .map((rows) {
          if (q.isEmpty) return rows;
          return rows
              .where((r) => r.title.toLowerCase().contains(q))
              .toList(growable: false);
        });
  }

  Stream<List<Message>> watchMessages(String conversationId) {
    return (select(messages)
          ..where((m) => m.conversationId.equals(conversationId))
          ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]))
        .watch();
  }

  Future<List<Attachment>> getAttachmentsForMessage(String messageId) {
    return (select(
      attachments,
    )..where((a) => a.messageId.equals(messageId))).get();
  }

  Future<List<Attachment>> getAttachmentsForConversation(
    String conversationId,
  ) async {
    final query = select(attachments).join([
      innerJoin(messages, messages.id.equalsExp(attachments.messageId)),
    ])..where(messages.conversationId.equals(conversationId));
    final rows = await query.get();
    return rows.map((r) => r.readTable(attachments)).toList(growable: false);
  }

  // ---- Downloads ----
  Stream<List<Download>> watchDownloads() {
    return (select(
      downloads,
    )..orderBy([(d) => OrderingTerm.desc(d.updatedAt)])).watch();
  }

  Future<List<Download>> getAllDownloads() => select(downloads).get();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final supportDir = await getApplicationSupportDirectory();
    final dbDir = Directory(p.join(supportDir.path, 'database'));
    if (!await dbDir.exists()) {
      await dbDir.create(recursive: true);
    }
    final file = File(p.join(dbDir.path, 'localmind.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
