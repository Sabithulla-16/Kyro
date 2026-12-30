import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';

/// Attachment review bottom sheet before running multimodal vision inference.
Future<bool> showAttachmentReviewSheet(
  BuildContext context, {
  required File file,
  required int sizeBytes,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    builder: (ctx) {
      final p = ctx.palette;
      final name = file.path.split(Platform.pathSeparator).last;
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
              Text(
                'Review attachment',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: AppRadii.cardBorder,
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Image.file(file, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                '$name · ${AppFormatters.bytes(sizeBytes)}',
                style: AppTypography.mono(ctx, fontSize: 11, color: p.muted),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Remove'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text('Use image'),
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
