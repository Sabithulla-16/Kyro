import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/model_loader_helper.dart';
import '../../../core/widgets/state_view.dart';
import '../../../core/widgets/status_pill.dart';

/// Screen 12 — Model Selection (immediately loads the tapped model off-thread).
class ModelSelectionScreen extends ConsumerStatefulWidget {
  const ModelSelectionScreen({super.key});

  @override
  ConsumerState<ModelSelectionScreen> createState() =>
      _ModelSelectionScreenState();
}

class _ModelSelectionScreenState extends ConsumerState<ModelSelectionScreen> {
  String _query = '';
  String _typeFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final modelsAsync = ref.watch(installedModelsProvider);
    final activeId = ref.watch(activeModelIdProvider);
    final inference = ref.watch(inferenceServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Select Model')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.xs,
              AppSpacing.screen,
              AppSpacing.md,
            ),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _query = v.toLowerCase()),
                  decoration: const InputDecoration(
                    hintText: 'Search installed models…',
                    prefixIcon: Icon(AppIcons.search),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    for (final f in const [
                      'all',
                      'text',
                      'vision',
                      'code',
                    ]) ...[
                      ChoiceChip(
                        label: Text(
                          f[0].toUpperCase() + f.substring(1),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: _typeFilter == f
                                    ? p.onPrimary
                                    : p.secondary,
                              ),
                        ),
                        selected: _typeFilter == f,
                        showCheckmark: false,
                        selectedColor: p.primary,
                        backgroundColor: p.surface,
                        onSelected: (_) => setState(() => _typeFilter = f),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: modelsAsync.when(
              loading: () => const StateView.loading(),
              error: (e, _) => StateView.error(
                title: 'Could not load models',
                message: e.toString(),
              ),
              data: (models) {
                final filtered = models.where((m) {
                  final matchQ =
                      _query.isEmpty ||
                      m.modelName.toLowerCase().contains(_query) ||
                      m.publisher.toLowerCase().contains(_query);
                  final matchT =
                      _typeFilter == 'all' || m.modelType == _typeFilter;
                  return matchQ && matchT;
                }).toList();

                if (filtered.isEmpty) {
                  return StateView.empty(
                    icon: AppIcons.layers,
                    title: 'No matching installed models',
                    message: 'Download models in Explore to use them offline.',
                    actionLabel: 'Explore models',
                    onAction: () => context.go('/explore'),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    0,
                    AppSpacing.screen,
                    AppSpacing.xl,
                  ),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, i) {
                    final m = filtered[i];
                    final isLoadedNow =
                        inference.isLoaded && inference.loadedModelId == m.id;
                    final selected = m.id == activeId || m.isLoaded;
                    return InkWell(
                      onTap: () async {
                        if (inference.isGenerating) {
                          inference.cancelGeneration();
                        }
                        final ok = await loadModelWithSheet(context, ref, m);
                        if (!context.mounted) return;
                        if (ok) {
                          showAppToast(context, 'Loaded ${m.modelName}');
                          context.pop();
                        }
                      },
                      borderRadius: AppRadii.cardBorder,
                      child: Container(
                        padding: AppSpacing.cardPadding,
                        decoration: BoxDecoration(
                          color: selected
                              ? p.primarySoft.withValues(alpha: 0.45)
                              : p.surface,
                          borderRadius: AppRadii.cardBorder,
                          border: Border.all(
                            color: selected ? p.primary : p.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m.modelName,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: AppSpacing.sm,
                                    runSpacing: AppSpacing.xs,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        '${m.quantization} · ${AppFormatters.bytes(m.fileSize)}',
                                        style: AppTypography.mono(
                                          context,
                                          fontSize: 11,
                                          color: p.muted,
                                        ),
                                      ),
                                      if (isLoadedNow)
                                        const StatusPill(
                                          label: 'Loaded',
                                          tone: StatusTone.success,
                                          showDot: true,
                                        )
                                      else if (selected)
                                        const StatusPill(
                                          label: 'Selected',
                                          tone: StatusTone.primary,
                                        ),
                                      if (m.modelType == 'vision')
                                        const StatusPill(
                                          label: 'Vision',
                                          tone: StatusTone.info,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              isLoadedNow
                                  ? AppIcons.checkCircle
                                  : AppIcons.circle,
                              color: isLoadedNow ? p.primary : p.muted,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
