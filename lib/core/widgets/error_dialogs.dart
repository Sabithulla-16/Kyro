import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../utils/formatters.dart';

/// Out-of-memory, unsupported model, and missing projector dialogs.
abstract final class ErrorDialogs {
  static Future<void> showOutOfMemory(
    BuildContext context, {
    required String modelName,
    required int estimatedBytes,
    required int availableBytes,
    VoidCallback? onExploreSmaller,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) {
        final p = ctx.palette;
        return AlertDialog(
          icon: Icon(AppIcons.cpu, color: p.error, size: AppIcons.xl),
          title: const Text('Not enough memory'),
          content: Text(
            '$modelName is estimated to need ${AppFormatters.bytes(estimatedBytes)} of RAM, '
            'but only ${AppFormatters.bytes(availableBytes)} is currently available.\n\n'
            'Close background apps, lower context length, or choose a smaller quantization (such as Q4_K_S or Q3_K_M).',
            style: Theme.of(ctx).textTheme.bodySmall?.copyWith(height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Dismiss'),
            ),
            if (onExploreSmaller != null)
              FilledButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  onExploreSmaller();
                },
                child: const Text('Find smaller model'),
              ),
          ],
        );
      },
    );
  }

  static Future<void> showUnsupportedModel(
    BuildContext context, {
    required String modelName,
    required String reason,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) {
        final p = ctx.palette;
        return AlertDialog(
          icon: Icon(AppIcons.block, color: p.warning, size: AppIcons.xl),
          title: const Text('Unsupported model'),
          content: Text(
            '$modelName cannot be loaded by the current llama.cpp runtime.\n\nReason: $reason',
            style: Theme.of(ctx).textTheme.bodySmall?.copyWith(height: 1.45),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  static Future<bool> showMissingProjector(
    BuildContext context, {
    required String modelName,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final p = ctx.palette;
        return AlertDialog(
          icon: Icon(AppIcons.imageOff, color: p.warning, size: AppIcons.xl),
          title: const Text('Projector file missing'),
          content: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              '$modelName is a vision model, but its matching mmproj projector file is missing or incomplete. '
              'Download the compatible projector file before analysing images.',
              style: Theme.of(ctx).textTheme.bodySmall?.copyWith(height: 1.45),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Open model details'),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }
}
