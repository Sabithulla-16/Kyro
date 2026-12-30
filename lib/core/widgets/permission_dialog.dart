import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';

/// Explains why a permission is needed and handles permanently denied states.
abstract final class PermissionDialogs {
  static Future<bool> showExplanation(
    BuildContext context, {
    required String title,
    required String reason,
    required IconData icon,
    String allowLabel = 'Allow',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final p = ctx.palette;
        return AlertDialog(
          icon: Icon(icon, color: p.primary, size: AppIcons.xl),
          title: Text(title),
          content: Text(
            reason,
            style: Theme.of(ctx).textTheme.bodySmall?.copyWith(height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(allowLabel),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  static Future<void> showDenied(
    BuildContext context, {
    required String permissionName,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) {
        final p = ctx.palette;
        return AlertDialog(
          icon: Icon(AppIcons.lock, color: p.warning, size: AppIcons.xl),
          title: Text('$permissionName access denied'),
          content: Text(
            'LocalMind does not have permission to use $permissionName. '
            'You can enable it in Android Settings whenever you want to use this feature.',
            style: Theme.of(ctx).textTheme.bodySmall?.copyWith(height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
          ],
        );
      },
    );
  }
}
