import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Displays model loading progress or actionable failure recovery.
class ModelLoadSheet extends StatelessWidget {
  const ModelLoadSheet({
    super.key,
    required this.modelName,
    required this.quantization,
    required this.stage,
    this.progress,
    this.errorMessage,
    this.onRetry,
    this.onDiagnostics,
    this.onClose,
  });

  final String modelName;
  final String quantization;
  final String stage;
  final double? progress;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onDiagnostics;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hasError = errorMessage != null && errorMessage!.isNotEmpty;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  hasError ? AppIcons.error : AppIcons.cpu,
                  color: hasError ? p.error : p.primary,
                  size: AppIcons.lg,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasError ? 'Failed to load model' : 'Loading model',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '$modelName · $quantization',
                        style: AppTypography.mono(
                          context,
                          fontSize: 11,
                          color: p.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (!hasError) ...[
              ClipRRect(
                borderRadius: AppRadii.pillBorder,
                child: LinearProgressIndicator(value: progress, minHeight: 5),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                stage,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: p.muted),
              ),
            ] else ...[
              Container(
                padding: AppSpacing.cardPadding,
                decoration: BoxDecoration(
                  color: p.error.withValues(alpha: 0.1),
                  borderRadius: AppRadii.mdBorder,
                  border: Border.all(color: p.error.withValues(alpha: 0.35)),
                ),
                child: Text(
                  errorMessage!,
                  style: AppTypography.mono(
                    context,
                    fontSize: 11,
                    color: p.error,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  if (onDiagnostics != null)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onDiagnostics,
                        child: const Text('Diagnostics'),
                      ),
                    ),
                  if (onDiagnostics != null && onRetry != null)
                    const SizedBox(width: AppSpacing.md),
                  if (onRetry != null)
                    Expanded(
                      child: FilledButton(
                        onPressed: onRetry,
                        child: const Text('Retry'),
                      ),
                    ),
                ],
              ),
              if (onClose != null) ...[
                const SizedBox(height: AppSpacing.xs),
                TextButton(onPressed: onClose, child: const Text('Close')),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
