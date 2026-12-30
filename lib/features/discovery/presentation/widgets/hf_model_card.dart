import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../../services/compatibility/compatibility_service.dart';
import '../../../../services/discovery/gguf_parser.dart';
import '../../../../services/discovery/hf_models.dart';
import '../../../../services/storage/device_info_service.dart';

/// Shared Warm Titanium model card used on Explore & Search.
/// Hides parameter count when unknown and uses `ModelCompatibilityService`
/// consistently with explicit `(est.)` labels.
class HfModelCard extends StatelessWidget {
  const HfModelCard({
    super.key,
    required this.model,
    required this.onTap,
    this.featured = false,
    this.deviceInfo,
  });

  final HfModelSummary model;
  final VoidCallback onTap;
  final bool featured;
  final DeviceHardwareInfo? deviceInfo;

  (String, StatusTone)? _deviceSuitability() {
    final b = GgufParser.parseParamBillions(model.parameterCount);
    final device = deviceInfo;
    if (b == null || device == null || device.totalRamBytes <= 0) return null;

    // Approximate Q4_K_M file size from parameter count (~0.62 GB per 1B params).
    final approxModelBytes = (b * 0.62 * 1024 * 1024 * 1024).round();
    const compat = ModelCompatibilityService();
    final est = compat.evaluate(
      device: device,
      modelBytes: approxModelBytes,
      isVision: model.modelType == ModelKind.vision,
    );
    final tone = switch (est.level) {
      CompatibilityLevel.recommended ||
      CompatibilityLevel.compatible => StatusTone.success,
      CompatibilityLevel.tight => StatusTone.warning,
      CompatibilityLevel.tooLarge ||
      CompatibilityLevel.unsupported => StatusTone.error,
    };
    return (est.badgeLabel, tone);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final typeLabel = switch (model.modelType) {
      ModelKind.vision => 'Vision',
      ModelKind.code => 'Code',
      ModelKind.text => 'Text',
    };
    final typeIcon = switch (model.modelType) {
      ModelKind.vision => AppIcons.eye,
      ModelKind.code => AppIcons.code,
      ModelKind.text => AppIcons.chat,
    };
    final hasKnownParams =
        model.parameterCount.isNotEmpty &&
        model.parameterCount.toLowerCase() != 'unknown';
    final suitability = _deviceSuitability();

    return Semantics(
      button: true,
      label: '${model.displayName} by ${model.owner}',
      child: InkWell(
        onTap: onTap,
        borderRadius: featured ? AppRadii.cardLgBorder : AppRadii.cardBorder,
        child: Container(
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: featured
                ? AppRadii.cardLgBorder
                : AppRadii.cardBorder,
            border: Border.all(
              color: featured ? p.primary.withValues(alpha: 0.45) : p.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              model.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: featured
                                  ? textTheme.headlineSmall
                                  : textTheme.titleMedium,
                            ),
                            StatusPill(
                              label: typeLabel,
                              tone: model.modelType == ModelKind.vision
                                  ? StatusTone.info
                                  : (featured
                                        ? StatusTone.primary
                                        : StatusTone.neutral),
                            ),
                            if (model.isGated)
                              const StatusPill(
                                label: 'Gated',
                                tone: StatusTone.warning,
                                icon: AppIcons.lock,
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          model.owner,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(color: p.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(
                    AppIcons.chevronRight,
                    color: p.muted,
                    size: AppIcons.md,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (hasKnownParams)
                    _MetaItem(
                      icon: typeIcon,
                      label: model.parameterCount,
                      mono: true,
                    ),
                  _MetaItem(
                    icon: AppIcons.downloads,
                    label: _compactCount(model.downloads),
                    mono: true,
                  ),
                  _MetaItem(
                    icon: AppIcons.heart,
                    label: _compactCount(model.likes),
                    mono: true,
                  ),
                  if (suitability != null)
                    StatusPill(
                      label: suitability.$1,
                      tone: suitability.$2,
                      showDot: true,
                    ),
                ],
              ),
              if (featured) ...[
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: onTap,
                  icon: const Icon(AppIcons.arrowRight, size: AppIcons.md),
                  label: const Text('View model'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _compactCount(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
    return value.toString();
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label, this.mono = false});

  final IconData icon;
  final String label;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: p.muted),
        const SizedBox(width: 4),
        Text(
          label,
          style: mono
              ? AppTypography.mono(context, fontSize: 11, color: p.secondary)
              : Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}
