import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/system_prompt.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_toast.dart';

/// Screen 14 — Inference Settings (includes editable System Prompt with reset).
class InferenceSettingsScreen extends ConsumerWidget {
  const InferenceSettingsScreen({super.key});

  Future<void> _editSystemPrompt(
    BuildContext context,
    WidgetRef ref,
    String? currentCustom,
  ) async {
    final controller = TextEditingController(
      text: (currentCustom != null && currentCustom.trim().isNotEmpty)
          ? currentCustom
          : KyroSystemPrompt.defaultBaseTemplate.trim(),
    );

    final result = await showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final p = ctx.palette;
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screen,
              0,
              AppSpacing.screen,
              MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'System prompt',
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Applied from your next message. Use {date} to insert the date fetched when a model loads.',
                  style: Theme.of(
                    ctx,
                  ).textTheme.bodySmall?.copyWith(color: p.muted),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: controller,
                  minLines: 6,
                  maxLines: 12,
                  style: AppTypography.mono(ctx, fontSize: 12),
                  decoration: const InputDecoration(
                    hintText: 'Enter system instructions…',
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop('__RESET__'),
                      child: const Text('Reset default'),
                    ),
                    const Spacer(),
                    OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton(
                      onPressed: () =>
                          Navigator.of(ctx).pop(controller.text.trim()),
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    controller.dispose();
    if (result == null) return;

    final db = ref.read(databaseProvider);
    if (result == '__RESET__' || result.isEmpty) {
      await db.setSetting(KyroSystemPrompt.settingsKey, '');
      if (context.mounted) {
        showAppToast(context, 'System prompt reset to default');
      }
    } else {
      await db.setSetting(KyroSystemPrompt.settingsKey, result);
      if (context.mounted) {
        showAppToast(context, 'System prompt saved');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final settingsAsync = ref.watch(globalInferenceSettingsProvider);
    final appSettings =
        ref.watch(appSettingsMapProvider).valueOrNull ?? const {};
    final customPrompt = appSettings[KyroSystemPrompt.settingsKey];
    final hasCustomPrompt =
        customPrompt != null && customPrompt.trim().isNotEmpty;
    final db = ref.read(databaseProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Inference Settings')),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (s) {
          Future<void> save(InferenceSettingsCompanion patch) => db
              .saveInferenceSettings(patch.copyWith(id: const Value('global')));

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.xs,
              AppSpacing.screen,
              AppSpacing.xxl,
            ),
            children: [
              // System Prompt Card
              InkWell(
                onTap: () => _editSystemPrompt(context, ref, customPrompt),
                borderRadius: AppRadii.cardBorder,
                child: Container(
                  padding: AppSpacing.cardPadding,
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: AppRadii.cardBorder,
                    border: Border.all(color: p.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            AppIcons.fileText,
                            size: AppIcons.md,
                            color: p.primary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'System prompt',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const Spacer(),
                          Text(
                            hasCustomPrompt ? 'Custom' : 'Default',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: hasCustomPrompt ? p.primary : p.muted,
                                ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            AppIcons.chevronRight,
                            size: AppIcons.md,
                            color: p.muted,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        hasCustomPrompt
                            ? customPrompt
                            : KyroSystemPrompt.defaultBaseTemplate.trim(),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: p.secondary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              Text(
                'Performance preset',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'faster', label: Text('Faster')),
                  ButtonSegment(value: 'balanced', label: Text('Balanced')),
                  ButtonSegment(value: 'quality', label: Text('Quality')),
                ],
                selected: {s.performancePreset},
                onSelectionChanged: (sel) {
                  final preset = sel.first;
                  final ctx = switch (preset) {
                    'faster' => 2048,
                    'quality' => 8192,
                    _ => 4096,
                  };
                  save(
                    InferenceSettingsCompanion(
                      performancePreset: Value(preset),
                      contextLength: Value(ctx),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),

              _SliderCard(
                title: 'CPU threads',
                valueLabel: s.cpuThreads == 0 ? 'Auto' : '${s.cpuThreads}',
                value: s.cpuThreads.toDouble(),
                min: 0,
                max: 8,
                divisions: 8,
                subtitle:
                    '0 selects the recommended thread count automatically.',
                onChanged: (v) => save(
                  InferenceSettingsCompanion(cpuThreads: Value(v.round())),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              Container(
                padding: AppSpacing.cardPadding,
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: AppRadii.cardBorder,
                  border: Border.all(color: p.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Context length',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        for (final ctx in const [2048, 4096, 8192, 16384])
                          ChoiceChip(
                            label: Text('${ctx ~/ 1024}K'),
                            selected: s.contextLength == ctx,
                            showCheckmark: false,
                            selectedColor: p.primary,
                            onSelected: (_) => save(
                              InferenceSettingsCompanion(
                                contextLength: Value(ctx),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              Container(
                padding: AppSpacing.cardPadding,
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: AppRadii.cardBorder,
                  border: Border.all(color: p.border),
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('GPU acceleration (experimental)'),
                  subtitle: const Text(
                    'CPU is the tested baseline. Falls back to CPU if unavailable.',
                  ),
                  value: s.gpuEnabled,
                  onChanged: (v) =>
                      save(InferenceSettingsCompanion(gpuEnabled: Value(v))),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              _SliderCard(
                title: 'Temperature',
                valueLabel: s.temperature.toStringAsFixed(2),
                value: s.temperature,
                min: 0.0,
                max: 2.0,
                divisions: 40,
                onChanged: (v) =>
                    save(InferenceSettingsCompanion(temperature: Value(v))),
              ),
              const SizedBox(height: AppSpacing.md),

              _SliderCard(
                title: 'Top-P',
                valueLabel: s.topP.toStringAsFixed(2),
                value: s.topP,
                min: 0.1,
                max: 1.0,
                divisions: 18,
                onChanged: (v) =>
                    save(InferenceSettingsCompanion(topP: Value(v))),
              ),
              const SizedBox(height: AppSpacing.md),

              _SliderCard(
                title: 'Top-K',
                valueLabel: '${s.topK}',
                value: s.topK.toDouble(),
                min: 1,
                max: 100,
                divisions: 99,
                onChanged: (v) =>
                    save(InferenceSettingsCompanion(topK: Value(v.round()))),
              ),
              const SizedBox(height: AppSpacing.md),

              _SliderCard(
                title: 'Max output tokens',
                valueLabel: '${s.maxTokens}',
                value: s.maxTokens.toDouble(),
                min: 128,
                max: 4096,
                divisions: 31,
                onChanged: (v) => save(
                  InferenceSettingsCompanion(maxTokens: Value(v.round())),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              _SliderCard(
                title: 'Repetition penalty',
                valueLabel: s.repetitionPenalty.toStringAsFixed(2),
                value: s.repetitionPenalty,
                min: 1.0,
                max: 1.5,
                divisions: 25,
                onChanged: (v) => save(
                  InferenceSettingsCompanion(repetitionPenalty: Value(v)),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              Container(
                padding: AppSpacing.cardPadding,
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: AppRadii.cardBorder,
                  border: Border.all(color: p.border),
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Keep model loaded'),
                  subtitle: Text(
                    'Auto-unload after ${s.autoUnloadMinutes} min when disabled.',
                  ),
                  value: s.keepModelLoaded,
                  onChanged: (v) => save(
                    InferenceSettingsCompanion(keepModelLoaded: Value(v)),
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

class _SliderCard extends StatelessWidget {
  const _SliderCard({
    required this.title,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.cardBorder,
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              const Spacer(),
              Text(
                valueLabel,
                style: AppTypography.mono(
                  context,
                  fontSize: 12,
                  color: p.primary,
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: p.muted),
            ),
          ],
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
