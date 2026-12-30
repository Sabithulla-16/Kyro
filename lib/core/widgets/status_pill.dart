import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum StatusTone { neutral, primary, success, warning, error, info }

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.icon,
    this.showDot = false,
    this.mono = false,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;
  final bool showDot;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (fg, bg, border) = switch (tone) {
      StatusTone.neutral => (p.secondary, p.elevated, p.border),
      StatusTone.primary => (
        p.primary,
        p.primarySoft,
        p.primary.withValues(alpha: 0.4),
      ),
      StatusTone.success => (
        p.success,
        p.success.withValues(alpha: 0.14),
        p.success.withValues(alpha: 0.35),
      ),
      StatusTone.warning => (
        p.warning,
        p.warning.withValues(alpha: 0.14),
        p.warning.withValues(alpha: 0.35),
      ),
      StatusTone.error => (
        p.error,
        p.error.withValues(alpha: 0.14),
        p.error.withValues(alpha: 0.35),
      ),
      StatusTone.info => (
        p.info,
        p.info.withValues(alpha: 0.14),
        p.info.withValues(alpha: 0.35),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.pillBorder,
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ] else if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: mono
                ? AppTypography.mono(context, fontSize: 11, color: fg)
                : Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailingLabel,
    this.onTrailingTap,
  });

  final String title;
  final String? trailingLabel;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: p.muted,
              letterSpacing: 0.6,
            ),
          ),
        ),
        if (trailingLabel != null && onTrailingTap != null)
          TextButton(
            onPressed: onTrailingTap,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(trailingLabel!),
          ),
      ],
    );
  }
}
