import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';

/// Notice sheet shown when a Hugging Face repository requires gated access / licence acceptance.
Future<bool> showGatedModelNotice(
  BuildContext context, {
  required String repoId,
  required String licence,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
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
                  Icon(AppIcons.lock, color: p.warning, size: 26),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Gated model & licence notice',
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                '$repoId is a gated Hugging Face repository (licence: $licence).\n\n'
                'To download it:\n'
                '1. Accept the model licence on huggingface.co.\n'
                '2. Add a read-scope Hugging Face access token in Settings.\n\n'
                'Your token is stored in Android secure storage and is only sent to huggingface.co.',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                  color: p.secondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text('Add token'),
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
