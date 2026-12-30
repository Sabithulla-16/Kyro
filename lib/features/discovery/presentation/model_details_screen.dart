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
import '../../../core/widgets/state_view.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../services/compatibility/compatibility_service.dart';
import '../../../services/discovery/hf_models.dart';
import '../../settings/presentation/hf_token_sheet.dart';
import 'widgets/gated_model_notice_sheet.dart';

/// Screen 6 — Model Details (live file tree, split GGUF grouping, mmproj pairing,
/// per-quant RAM estimate, and download enqueueing).
class ModelDetailsScreen extends ConsumerStatefulWidget {
  const ModelDetailsScreen({super.key, required this.repoId});
  final String repoId;

  @override
  ConsumerState<ModelDetailsScreen> createState() => _ModelDetailsScreenState();
}

class _ModelDetailsScreenState extends ConsumerState<ModelDetailsScreen> {
  HfModelDetails? _details;
  ModelVariant? _selectedVariant;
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
      if (!mounted) return;
      setState(() {
        _details = details;
        _selectedVariant = _pickDefaultVariant(details.variants);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  ModelVariant? _pickDefaultVariant(List<ModelVariant> variants) {
    if (variants.isEmpty) return null;
    for (final v in variants) {
      if (v.quantization == 'Q4_K_M') return v;
    }
    return variants.first;
  }

  Future<void> _startDownload() async {
    final details = _details;
    final variant = _selectedVariant;
    if (details == null || variant == null) return;

    if (details.summary.isGated) {
      final hasToken = await ref.read(secureTokenServiceProvider).hasHfToken();
      if (!hasToken && mounted) {
        final addToken = await showGatedModelNotice(
          context,
          repoId: details.summary.id,
          licence: details.licence,
        );
        if (addToken && mounted) {
          await showHfTokenSheet(context);
        }
        return;
      }
    }

    setState(() => _enqueueing = true);
    try {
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
    final compat = ref.watch(compatibilityServiceProvider);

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
                      _InfoLine(
                        label: 'Parameters',
                        value: _details!.summary.parameterCount,
                      ),
                      const Divider(height: AppSpacing.lg),
                      _InfoLine(label: 'Format', value: 'GGUF (llama.cpp)'),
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

                Text('Available quantizations', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Memory fit values are estimates for a 4K context window.',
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
                        final device = deviceAsync.valueOrNull;
                        final est = device != null
                            ? compat.evaluate(
                                device: device,
                                modelBytes: variant.totalBytes,
                                mmprojBytes:
                                    variant.projectorFile?.sizeBytes ?? 0,
                                isVision: _details!.hasVisionCapability,
                              )
                            : null;
                        final tone = switch (est?.level) {
                          CompatibilityLevel.recommended ||
                          CompatibilityLevel.compatible => StatusTone.success,
                          CompatibilityLevel.tight => StatusTone.warning,
                          CompatibilityLevel.tooLarge ||
                          CompatibilityLevel.unsupported => StatusTone.error,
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
                                              '~${AppFormatters.bytes(est.estimatedRamBytes)} RAM est.',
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
