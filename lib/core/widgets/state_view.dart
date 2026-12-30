import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';

enum StateViewKind { loading, empty, error, offline }

/// Reusable Warm Titanium state widget used by every data screen.
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.kind,
    required this.title,
    this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  const StateView.loading({super.key, this.title = 'Loading…', this.message})
    : kind = StateViewKind.loading,
      icon = null,
      actionLabel = null,
      onAction = null,
      secondaryLabel = null,
      onSecondary = null;

  const StateView.empty({
    super.key,
    required this.title,
    this.message,
    this.icon = AppIcons.inbox,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  }) : kind = StateViewKind.empty;

  const StateView.error({
    super.key,
    required this.title,
    this.message,
    this.icon = AppIcons.error,
    this.actionLabel = 'Retry',
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  }) : kind = StateViewKind.error;

  const StateView.offline({
    super.key,
    this.title = 'You are offline',
    this.message =
        'Local chat and installed models still work. Connect to the internet to browse or download new models.',
    this.icon = AppIcons.wifiOff,
    this.actionLabel = 'Retry',
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  }) : kind = StateViewKind.offline;

  final StateViewKind kind;
  final String title;
  final String? message;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final accent = switch (kind) {
      StateViewKind.loading => p.primary,
      StateViewKind.empty => p.muted,
      StateViewKind.error => p.error,
      StateViewKind.offline => p.warning,
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (kind == StateViewKind.loading)
                SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: p.primary,
                  ),
                )
              else
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadii.card),
                    border: Border.all(color: accent.withValues(alpha: 0.35)),
                  ),
                  child: Icon(
                    icon ?? AppIcons.info,
                    color: accent,
                    size: AppIcons.xl,
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (message != null && message!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: p.muted, height: 1.45),
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpacing.xl),
                FilledButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
              if (secondaryLabel != null && onSecondary != null) ...[
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: onSecondary,
                  child: Text(secondaryLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
