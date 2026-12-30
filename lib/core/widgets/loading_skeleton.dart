import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';

/// Subtle Warm Titanium loading skeleton list (respects reduced motion).
class LoadingSkeletonList extends StatefulWidget {
  const LoadingSkeletonList({
    super.key,
    this.itemCount = 4,
    this.itemHeight = 108,
  });

  final int itemCount;
  final double itemHeight;

  @override
  State<LoadingSkeletonList> createState() => _LoadingSkeletonListState();
}

class _LoadingSkeletonListState extends State<LoadingSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.4;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.xs,
        AppSpacing.screen,
        AppSpacing.xl,
      ),
      itemCount: widget.itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final barColor = Color.lerp(
              p.elevated,
              p.border,
              _controller.value * 0.65,
            )!;
            return Container(
              height: widget.itemHeight,
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: AppRadii.cardBorder,
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      _Bar(width: 150, height: 14, color: barColor),
                      const Spacer(),
                      _Bar(width: 60, height: 20, color: barColor, pill: true),
                    ],
                  ),
                  _Bar(width: 96, height: 11, color: barColor),
                  Row(
                    children: [
                      _Bar(width: 56, height: 18, color: barColor, pill: true),
                      const SizedBox(width: AppSpacing.sm),
                      _Bar(width: 72, height: 18, color: barColor, pill: true),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.width,
    required this.height,
    required this.color,
    this.pill = false,
  });

  final double width;
  final double height;
  final Color color;
  final bool pill;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.fast,
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: pill ? AppRadii.pillBorder : BorderRadius.circular(6),
      ),
    );
  }
}
