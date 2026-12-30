import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';

class DeleteFileEntry {
  const DeleteFileEntry({required this.label, required this.bytes});
  final String label;
  final int bytes;
}

/// Reusable bottom sheet showing affected files and exact space recovered
/// before any destructive deletion (`docs/SPECS.md` §15).
Future<bool> showConfirmDeleteSheet(
  BuildContext context, {
  required String title,
  required String message,
  required List<DeleteFileEntry> files,
  String confirmLabel = 'Delete',
}) async {
  final totalBytes = files.fold<int>(0, (sum, f) => sum + f.bytes);
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      final p = ctx.palette;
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
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: p.error.withValues(alpha: 0.14),
                      borderRadius: AppRadii.mdBorder,
                    ),
                    child: Icon(
                      AppIcons.trash,
                      color: p.error,
                      size: AppIcons.md,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                message,
                style: Theme.of(
                  ctx,
                ).textTheme.bodySmall?.copyWith(color: p.secondary),
              ),
              if (files.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: AppSpacing.cardPadding,
                  decoration: BoxDecoration(
                    color: p.elevated,
                    borderRadius: AppRadii.cardBorder,
                    border: Border.all(color: p.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'AFFECTED FILES',
                        style: Theme.of(ctx).textTheme.labelSmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (final file in files)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  file.label,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.mono(
                                    ctx,
                                    fontSize: 11,
                                    color: p.secondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                AppFormatters.bytes(file.bytes),
                                style: AppTypography.mono(
                                  ctx,
                                  fontSize: 11,
                                  color: p.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Divider(height: AppSpacing.lg),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Space recovered',
                            style: Theme.of(ctx).textTheme.labelMedium,
                          ),
                          Text(
                            AppFormatters.bytes(totalBytes),
                            style: AppTypography.mono(
                              ctx,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: p.success,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.error,
                        foregroundColor: Theme.of(ctx).colorScheme.onError,
                      ),
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: Text(confirmLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}
