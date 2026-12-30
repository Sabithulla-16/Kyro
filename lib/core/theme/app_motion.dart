import 'package:flutter/widgets.dart';

/// Subtle motion tokens (150–250 ms) that respect the user's reduced-motion
/// accessibility preference.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration splashHold = Duration(milliseconds: 2500);
  static const Curve curve = Curves.easeOutCubic;

  static Duration of(BuildContext context, [Duration base = normal]) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Duration.zero;
    }
    return base;
  }
}
