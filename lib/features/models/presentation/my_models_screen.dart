import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/confirm_delete_sheet.dart';
import '../../../core/widgets/kyro_menu.dart';
import '../../../core/widgets/model_loader_helper.dart';
import '../../../core/widgets/state_view.dart';
import '../../../core/widgets/status_pill.dart';

/// Screen 8 — My Models (manage installed GGUF models & projectors).
class MyModelsScreen extends ConsumerWidget {
  const MyModelsScreen({super.key});

  Future<void> _renameModel(
    BuildContext context,
    WidgetRef ref,
    Model model,
  ) async {
    final controller = TextEditingController(text: model.modelName);
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename model'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Display name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (newName == null || newName.isEmpty) return;
    final db = ref.read(databaseProvider);
    await (db.update(db.models)..where((m) => m.id.equals(model.id))).write(
      ModelsCompanion(modelName: Value(newName)),
    );
  }

  Future<void> _deleteModel(
    BuildContext context,
    WidgetRef ref,
    Model model,
  ) async {
    final db = ref.read(databaseProvider);
    final files = await db.getFilesForModel(model.id);
    if (!context.mounted) return;

    final confirmed = await showConfirmDeleteSheet(
      context,
      title: 'Delete ${model.modelName}?',
      message:
          'This removes the downloaded GGUF files from your device. Your chat history will be preserved.',
      files: [
        for (final f in files)
          DeleteFileEntry(label: f.filename, bytes: f.fileSize),
      ],
      confirmLabel: 'Delete model',
    );
    if (!confirmed) return;

    final inference = ref.read(inferenceServiceProvider);
    if (inference.loadedModelId == model.id) {
      inference.unloadModel();
      ref.read(activeModelIdProvider.notifier).state = null;
    }

    await ref.read(modelStorageServiceProvider).deleteModelFolder(model.id);
    await (db.delete(db.models)..where((m) => m.id.equals(model.id))).go();
    ref.invalidate(storageBreakdownProvider);
  }

  Future<void> _useModel(
    BuildContext context,
    WidgetRef ref,
    Model model,
  ) async {
    final file = File(model.localModelPath);
    if (!await file.exists()) {
      if (!context.mounted) return;
      showAppToast(
        context,
        'Model file is missing from storage. Re-download it.',
      );
      return;
    }
    if (!context.mounted) return;
    final ok = await loadModelWithSheet(context, ref, model);
    if (!context.mounted || !ok) return;
    context.go('/chat');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final modelsAsync = ref.watch(installedModelsProvider);
    final storageAsync = ref.watch(storageBreakdownProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Models'),
        actions: [
          TextButton.icon(
            onPressed: () => context.go('/downloads'),
            icon: const Icon(AppIcons.downloads, size: 18),
            label: const Text('Downloads'),
          ),
        ],
      ),
      body: modelsAsync.when(
        loading: () => const StateView.loading(title: 'Reading local models…'),
        error: (e, _) => StateView.error(
          title: 'Could not read models',
          message: e.toString(),
        ),
        data: (models) {
          if (models.isEmpty) {
            return StateView.empty(
              icon: AppIcons.layers,
              title: 'No models installed',
              message:
                  'Download a compatible GGUF model from Explore to run AI completely offline.',
              actionLabel: 'Explore models',
              onAction: () => context.go('/explore'),
            );
          }

          final totalBytes =
              (storageAsync.valueOrNull?.modelsBytes ?? 0) +
              (storageAsync.valueOrNull?.projectorsBytes ?? 0);

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.xs,
              AppSpacing.screen,
              AppSpacing.xl,
            ),
            children: [
              Row(
                children: [
                  Text(
                    '${models.length} installed',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  StatusPill(
                    label: AppFormatters.bytes(totalBytes),
                    tone: StatusTone.primary,
                    mono: true,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final m in models)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Container(
                    padding: AppSpacing.cardPadding,
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: AppRadii.cardLgBorder,
                      border: Border.all(
                        color: m.isLoaded
                            ? p.primary.withValues(alpha: 0.6)
                            : p.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                m.modelName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            if (m.isLoaded)
                              const StatusPill(
                                label: 'Active',
                                tone: StatusTone.success,
                                showDot: true,
                              ),
                            KyroMenuButton<String>(
                              items: const [
                                KyroMenuItem(
                                  value: 'details',
                                  label: 'View details',
                                  icon: AppIcons.info,
                                ),
                                KyroMenuItem(
                                  value: 'rename',
                                  label: 'Rename',
                                  icon: AppIcons.newChat,
                                ),
                                KyroMenuItem(
                                  value: 'delete',
                                  label: 'Delete',
                                  icon: AppIcons.trash,
                                  isDestructive: true,
                                ),
                              ],
                              onSelected: (value) {
                                if (value == 'rename') {
                                  _renameModel(context, ref, m);
                                } else if (value == 'delete') {
                                  _deleteModel(context, ref, m);
                                } else if (value == 'details') {
                                  final parts = m.repositoryId.split('/');
                                  if (parts.length == 2) {
                                    context.push(
                                      '/explore/model/${Uri.encodeComponent(parts[0])}/${Uri.encodeComponent(parts[1])}',
                                    );
                                  }
                                }
                              },
                            ),
                          ],
                        ),
                        Text(
                          m.publisher,
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: p.muted),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            StatusPill(label: m.quantization, mono: true),
                            StatusPill(
                              label: AppFormatters.bytes(m.fileSize),
                              mono: true,
                            ),
                            if (m.modelType == 'vision')
                              StatusPill(
                                label: m.hasVisionProjector
                                    ? 'Vision + mmproj'
                                    : 'Missing mmproj',
                                tone: m.hasVisionProjector
                                    ? StatusTone.info
                                    : StatusTone.warning,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        FilledButton.icon(
                          onPressed: () => _useModel(context, ref, m),
                          icon: Icon(
                            m.isLoaded ? AppIcons.chat : AppIcons.play,
                            size: 18,
                          ),
                          label: Text(m.isLoaded ? 'Open chat' : 'Use model'),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
