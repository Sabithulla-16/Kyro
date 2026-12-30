import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';

class KyroMenuItem<T> {
  const KyroMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.isDestructive = false,
  });

  final T value;
  final String label;
  final IconData? icon;
  final bool isDestructive;
}

/// Custom Warm Titanium popup menu button replacing default Material three-dots menus.
class KyroMenuButton<T> extends StatelessWidget {
  const KyroMenuButton({
    super.key,
    required this.items,
    required this.onSelected,
    this.tooltip = 'More options',
    this.icon = AppIcons.more,
  });

  final List<KyroMenuItem<T>> items;
  final ValueChanged<T> onSelected;
  final String tooltip;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return PopupMenuButton<T>(
      tooltip: tooltip,
      icon: Icon(icon, size: AppIcons.md, color: p.secondary),
      color: p.elevated,
      elevation: 4,
      offset: const Offset(0, 8),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.cardBorder,
        side: BorderSide(color: p.border),
      ),
      onSelected: onSelected,
      itemBuilder: (ctx) => [
        for (final item in items)
          PopupMenuItem<T>(
            value: item.value,
            height: 44,
            child: Row(
              children: [
                if (item.icon != null) ...[
                  Icon(
                    item.icon,
                    size: AppIcons.md - 2,
                    color: item.isDestructive ? p.error : p.primary,
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                Text(
                  item.label,
                  style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    color: item.isDestructive ? p.error : p.text,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
