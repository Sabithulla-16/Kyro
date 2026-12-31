import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/state_view.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../services/compatibility/compatibility_service.dart';
import '../../../services/discovery/hf_models.dart';
import '../../../services/storage/device_info_service.dart';
import '../../settings/presentation/hf_token_sheet.dart';
import 'widgets/gated_model_notice_sheet.dart';

/// Screen 6 — Model Details (live file tree, split GGUF grouping, mmproj pairing,
/// unified compatibility preselection, storage check, downloaded badge, and
/// download enqueueing).
class ModelDetailsScreen extends ConsumerStatefulWidget {
  const ModelDetailsScreen({super.key, required this.repoId});
  final String repoId;

  @override
  ConsumerState<ModelDetailsScreen> createState() => _ModelDetailsScreenState();
}

class _ModelDetailsScreenState extends ConsumerState<ModelDetailsScreen> {
  HfModelDetails? _details;
  ModelVariant? _selectedVariant;
  String? _preselectReason;
  bool _noRecommendedVariant = false;
  bool _loading = true;
  bool _enqueueing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final details = await ref
          .read(hfDiscoveryServiceProvider)
          .fetchModelDetails(widget.repoId);
      final device = await ref.read(deviceHardwareInfoProvider.future);
      final settings = await ref.read(databaseProvider).getInferenceSettings();
      final compat = ref.read(compatibilityServiceProvider);

      if (!mounted) return;
      final selection = _pickBestVariant(
        details: details,
        device: device,
        compat: compat,
        contextLength: settings.contextLength,
      );
      setState(() {
        _details = details;
        _selectedVariant = selection.variant;
        _preselectReason = selection.reason;
        _noRecommendedVariant = selection.noneQualifies;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  ({ModelVariant? variant, String? reason, bool noneQualifies})
  _pickBestVariant({
    required HfModelDetails details,
    required DeviceHardwareInfo device,
    required ModelCompatibilityService compat,
    required int contextLength,
  }) {
    final variants = details.variants;
    if (variants.isEmpty) {
      return (variant: null, reason: null, noneQualifies: false);
    }

    // Score every variant against deviceFit using the user's context length.
    final evaluated = <(ModelVariant, CompatibilityEstimate)>[];
    for (final v in variants) {
      final est = compat.evaluate(
        device: device,
        modelBytes: v.totalBytes,
        mmprojBytes: v.projectorFile?.sizeBytes ?? 0,
        contextLength: contextLength,
        isVision: details.hasVisionCapability,
        mode: CompatibilityMode.deviceFit,
      );
      evaluated.add((v, est));
    }

    final qualifying = evaluated
        .where((e) => e.$2.isRecommendedOrCompatible)
        .toList(growable: false);

    if (qualifying.isNotEmpty) {
      // Prefer Q4_K_M if it qualifies.
      for (final pair in qualifying) {
        if (pair.$1.quantization == 'Q4_K_M') {
          return (
            variant: pair.$1,
            reason:
                'Preselected Q4_K_M: best quality-to-size balance rated ${pair.$2.level == CompatibilityLevel.recommended ? 'Recommended' : 'Compatible'} for your device.',
            noneQualifies: false,
          );
        }
      }
      // Otherwise prefer Recommended over Compatible, then smallest size.
      final sorted = List.of(qualifying)
        ..sort((a, b) {
          final rankA = a.$2.level == CompatibilityLevel.recommended ? 0 : 1;
          final rankB = b.$2.level == CompatibilityLevel.recommended ? 0 : 1;
          if (rankA != rankB) return rankA.compareTo(rankB);
          return a.$1.combinedBytes.compareTo(b.$1.combinedBytes);
        });
      final best = sorted.first;
      return (
        variant: best.$1,
        reason:
            'Preselected ${best.$1.quantization}: rated ${best.$2.level == CompatibilityLevel.recommended ? 'Recommended' : 'Compatible'} for your device memory.',
        noneQualifies: false,
      );
    }

    // No variant qualified as Recommended/Compatible: select the smallest one and suggest a smaller model.
    final sortedBySize = List.of(evaluated)
      ..sort((a, b) => a.$1.combinedBytes.compareTo(b.$1.combinedBytes));
    final smallest = sortedBySize.first;
    final hasUnknownRam = smallest.$2.level == CompatibilityLevel.unknown;
    return (
      variant: smallest.$1,
      reason: hasUnknownRam
          ? 'Preselected smallest variant (${smallest.$1.quantization}). RAM metrics could not be read.'
          : 'No quantization is rated Recommended or Compatible for your device. Consider choosing a smaller model.',
      noneQualifies: !hasUnknownRam,
    );
  }

  Model? _findInstalled(List<Model> installedModels, ModelVariant variant) {
    final repoLower = widget.repoId.toLowerCase();
    final quantLower = variant.quantization.toLowerCase();
    final primaryBasename = variant.files.isNotEmpty
        ? variant.files.first.filename.split('/').last.toLowerCase()
        : '';
    for (final m in installedModels) {
      if (!m.isInstalled) continue;
      if (m.repositoryId.toLowerCase() != repoLower ||
          m.quantization.toLowerCase() != quantLower) {
        continue;
      }
      // Disambiguate variants sharing repositoryId + quantization by file identity.
      if (primaryBasename.isNotEmpty) {
        final localBase = m.localModelPath
            .replaceAll('\\', '/')
            .split('/')
            .last
            .toLowerCase();
        if (localBase.isNotEmpty && localBase != primaryBasename) {
          continue;
        }
      }
      return m;
    }
    return null;
  }

  Future<void> _startDownload() async {
    final details = _details;
    final variant = _selectedVariant;
    if (details == null || variant == null || _enqueueing) return;

    setState(() => _enqueueing = true);
    try {
      if (details.summary.isGated) {
        final hasToken = await ref
            .read(secureTokenServiceProvider)
            .hasHfToken();
        if (!mounted) return;
        if (!hasToken) {
          final addToken = await showGatedModelNotice(
            context,
            repoId: details.summary.id,
            licence: details.licence,
          );
          if (!mounted) return;
          if (addToken) {
            await showHfTokenSheet(context);
          }
          return;
        }
      }

      // Refresh device storage & RAM before enqueueing download.
      ref.invalidate(deviceHardwareInfoProvider);
      final device = await ref.read(deviceHardwareInfoProvider.future);
      if (!mounted) return;
      final settings = await ref.read(databaseProvider).getInferenceSettings();
      if (!mounted) return;
      final compat = ref.read(compatibilityServiceProvider);

      final neededBytes =
          ModelCompatibilityService.requiredDownloadStorageBytes(
            variant.combinedBytes,
          );
      if (device.totalStorageBytes > 0 &&
          device.availableStorageBytes < neededBytes) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Not enough storage'),
            content: Text(
              'This download needs ${AppFormatters.bytes(neededBytes)} free '
              '(including 128 MB safety margin), but only '
              '${AppFormatters.bytes(device.availableStorageBytes)} is available.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Close'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.push('/settings/storage');
                },
                child: const Text('Storage Management'),
              ),
            ],
          ),
        );
        return;
      }

      final est = compat.evaluate(
        device: device,
        modelBytes: variant.totalBytes,
        mmprojBytes: variant.projectorFile?.sizeBytes ?? 0,
        contextLength: settings.contextLength,
        isVision: details.hasVisionCapability,
        mode: CompatibilityMode.deviceFit,
      );
      if (est.level == CompatibilityLevel.tooLarge) {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Too large for this device'),
            content: Text(
              '${details.summary.displayName} (${variant.quantization}) needs roughly '
              '${AppFormatters.bytes(est.estimatedRamBytes)} (${est.qualifierLabel}), '
              'which exceeds your device\'s safe memory budget. Download anyway?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Download anyway'),
              ),
            ],
          ),
        );
        if (!mounted || proceed != true) return;
      }

      await ref
          .read(downloadManagerProvider)
          .enqueueVariant(details: details, variant: variant);
      if (!mounted) return;
      showAppToast(
        context,
        'Added ${details.summary.displayName} (${variant.quantization}) to downloads.',
        action: SnackBarAction(
          label: 'View',
          onPressed: () => context.go('/downloads'),
        ),
      );
      context.go('/downloads');
    } catch (e) {
      if (!mounted) return;
      showAppToast(context, 'Failed to start download: $e');
    } finally {
      if (mounted) setState(() => _enqueueing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final deviceAsync = ref.watch(deviceHardwareInfoProvider);
    final settingsAsync = ref.watch(globalInferenceSettingsProvider);
    final installedModels =
        ref.watch(installedModelsProvider).valueOrNull ?? const <Model>[];
    final compat = ref.watch(compatibilityServiceProvider);
    final contextLength = settingsAsync.valueOrNull?.contextLength ?? 4096;

    final selectedInstalled = _selectedVariant != null
        ? _findInstalled(installedModels, _selectedVariant!)
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Model Details')),
      body: _loading
          ? const StateView.loading(
              title: 'Inspecting repository…',
              message: 'Reading GGUF variants and projector files.',
            )
          : _error != null
          ? StateView.error(
              title: 'Could not load model',
              message: _error,
              onAction: _loadDetails,
            )
          : _details == null
          ? StateView.empty(
              title: 'No details available',
              actionLabel: 'Retry',
              onAction: _loadDetails,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                AppSpacing.xxl,
              ),
              children: [
                Text(
                  _details!.summary.displayName,
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  _details!.summary.id,
                  style: AppTypography.mono(
                    context,
                    fontSize: 12,
                    color: p.muted,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    StatusPill(
                      label: _details!.summary.modelType.name.toUpperCase(),
                      tone: _details!.hasVisionCapability
                          ? StatusTone.info
                          : StatusTone.primary,
                    ),
                    StatusPill(
                      label: _details!.architecture,
                      tone: StatusTone.neutral,
                      mono: true,
                    ),
                    StatusPill(
                      label:
                          'rev ${_details!.revision.substring(0, _details!.revision.length.clamp(0, 7))}',
                      tone: StatusTone.neutral,
                      mono: true,
                    ),
                    if (_details!.summary.isGated)
                      const StatusPill(
                        label: 'Gated',
                        tone: StatusTone.warning,
                        icon: AppIcons.lock,
                      ),
                    if (selectedInstalled != null)
                      const StatusPill(
                        label: 'Downloaded',
                        tone: StatusTone.success,
                        icon: AppIcons.checkCircle,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  _details!.description,
                  style: textTheme.bodyMedium?.copyWith(color: p.secondary),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Metadata grid
                Container(
                  padding: AppSpacing.cardPadding,
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: AppRadii.cardBorder,
                    border: Border.all(color: p.border),
                  ),
                  child: Column(
                    children: [
                      if (_details!.summary.parameterCount.isNotEmpty &&
                          _details!.summary.parameterCount.toLowerCase() !=
                              'unknown') ...[
                        _InfoLine(
                          label: 'Parameters',
                          value: _details!.summary.parameterCount,
                        ),
                        const Divider(height: AppSpacing.lg),
                      ],
                      const _InfoLine(
                        label: 'Format',
                        value: 'GGUF (llama.cpp)',
                      ),
                      const Divider(height: AppSpacing.lg),
                      _InfoLine(label: 'Licence', value: _details!.licence),
                      const Divider(height: AppSpacing.lg),
                      _InfoLine(
                        label: 'Vision projector',
                        value: _details!.projectors.isNotEmpty
                            ? 'Found (${_details!.projectors.length})'
                            : 'None',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                if (_preselectReason != null) ...[
                  Container(
                    padding: AppSpacing.cardPadding,
                    decoration: BoxDecoration(
                      color: _noRecommendedVariant
                          ? p.warning.withValues(alpha: 0.1)
                          : p.elevated,
                      borderRadius: AppRadii.cardBorder,
                      border: Border.all(
                        color: _noRecommendedVariant
                            ? p.warning.withValues(alpha: 0.4)
                            : p.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              _noRecommendedVariant
                                  ? AppIcons.warning
                                  : AppIcons.sparkles,
                              size: 18,
                              color: _noRecommendedVariant
                                  ? p.warning
                                  : p.primary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                _preselectReason!,
                                style: textTheme.bodySmall?.copyWith(
                                  color: p.text,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_noRecommendedVariant) ...[
                          const SizedBox(height: AppSpacing.sm),
                          TextButton.icon(
                            onPressed: () => context.push('/explore/search'),
                            icon: const Icon(AppIcons.search, size: 16),
                            label: const Text('Find a smaller model'),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],

                Text('Available quantizations', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Memory fit values are estimates for a ${contextLength ~/ 1024}K context window.',
                  style: textTheme.bodySmall?.copyWith(color: p.muted),
                ),
                const SizedBox(height: AppSpacing.md),

                if (_details!.variants.isEmpty)
                  const StateView.empty(
                    title: 'No GGUF files found',
                    message:
                        'This repository does not contain compatible .gguf model files.',
                  )
                else
                  for (final variant in _details!.variants) ...[
                    Builder(
                      builder: (context) {
                        final selected = _selectedVariant == variant;
                        final installed = _findInstalled(
                          installedModels,
                          variant,
                        );
                        final device = deviceAsync.valueOrNull;
                        final est = device != null
                            ? compat.evaluate(
                                device: device,
                                modelBytes: variant.totalBytes,
                                mmprojBytes:
                                    variant.projectorFile?.sizeBytes ?? 0,
                                contextLength: contextLength,
                                isVision: _details!.hasVisionCapability,
                                mode: CompatibilityMode.deviceFit,
                              )
                            : null;
                        final tone = switch (est?.level) {
                          CompatibilityLevel.recommended ||
                          CompatibilityLevel.compatible => StatusTone.success,
                          CompatibilityLevel.tight => StatusTone.warning,
                          CompatibilityLevel.tooLarge ||
                          CompatibilityLevel.unsupported => StatusTone.error,
                          CompatibilityLevel.unknown ||
                          null => StatusTone.neutral,
                        };

                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: InkWell(
                            onTap: () =>
                                setState(() => _selectedVariant = variant),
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
                                  width: selected ? 1.5 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        variant.quantization,
                                        style: AppTypography.mono(
                                          context,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: selected ? p.primary : p.text,
                                        ),
                                      ),
                                      if (installed != null) ...[
                                        const SizedBox(width: AppSpacing.sm),
                                        const StatusPill(
                                          label: 'Downloaded',
                                          tone: StatusTone.success,
                                          icon: AppIcons.checkCircle,
                                        ),
                                      ],
                                      if (variant.isSplit) ...[
                                        const SizedBox(width: AppSpacing.sm),
                                        StatusPill(
                                          label:
                                              '${variant.files.length} shards',
                                          tone: StatusTone.neutral,
                                        ),
                                      ],
                                      const Spacer(),
                                      Text(
                                        AppFormatters.bytes(
                                          variant.combinedBytes,
                                        ),
                                        style: AppTypography.mono(
                                          context,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Wrap(
                                    spacing: AppSpacing.sm,
                                    runSpacing: AppSpacing.xs,
                                    children: [
                                      if (est != null)
                                        StatusPill(
                                          label: est.badgeLabel,
                                          tone: tone,
                                          showDot: true,
                                        ),
                                      if (est != null)
                                        StatusPill(
                                          label:
                                              '~${AppFormatters.bytes(est.estimatedRamBytes)} RAM (${est.qualifierLabel})',
                                          tone: StatusTone.neutral,
                                          mono: true,
                                        ),
                                      if (variant.projectorFile != null)
                                        const StatusPill(
                                          label: '+ mmproj',
                                          tone: StatusTone.info,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],

                const SizedBox(height: AppSpacing.lg),
                if (selectedInstalled != null)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.push('/models'),
                          icon: const Icon(AppIcons.layers, size: AppIcons.md),
                          label: const Text('My Models'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            ref.read(activeModelIdProvider.notifier).state =
                                selectedInstalled.id;
                            context.go('/chat');
                          },
                          icon: const Icon(AppIcons.chat, size: AppIcons.md),
                          label: const Text('Open in Chat'),
                        ),
                      ),
                    ],
                  )
                else
                  FilledButton.icon(
                    onPressed: (_selectedVariant == null || _enqueueing)
                        ? null
                        : _startDownload,
                    icon: _enqueueing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(AppIcons.downloads),
                    label: Text(
                      _selectedVariant == null
                          ? 'Select a quantization'
                          : 'Download ${_selectedVariant!.quantization} (${AppFormatters.bytes(_selectedVariant!.combinedBytes)})',
                    ),
                  ),
              ],
            ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: p.muted),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.mono(context, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
