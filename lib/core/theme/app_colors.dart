import 'package:flutter/material.dart';

/// Single source of truth for LocalMind Warm Titanium colour tokens.
/// Anchored to `docs/SPECS.md` section 13.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.elevated,
    required this.primary,
    required this.primarySoft,
    required this.onPrimary,
    required this.secondary,
    required this.text,
    required this.muted,
    required this.border,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
  });

  final Color background;
  final Color surface;
  final Color elevated;
  final Color primary;
  final Color primarySoft;
  final Color onPrimary;
  final Color secondary;
  final Color text;
  final Color muted;
  final Color border;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;

  static const AppPalette dark = AppPalette(
    background: Color(0xFF171717),
    surface: Color(0xFF202020),
    elevated: Color(0xFF292929),
    primary: Color(0xFFD6B77A),
    primarySoft: Color(0xFF3B3220),
    onPrimary: Color(0xFF1B160B),
    secondary: Color(0xFFB9B9B9),
    text: Color(0xFFF5F5F5),
    muted: Color(0xFFA3A3A3),
    border: Color(0xFF353535),
    success: Color(0xFF42A879),
    warning: Color(0xFFD6A34C),
    error: Color(0xFFD96B65),
    info: Color(0xFF719BCB),
  );

  static const AppPalette light = AppPalette(
    background: Color(0xFFF6F5F2),
    surface: Color(0xFFFFFFFF),
    elevated: Color(0xFFF0EEE9),
    primary: Color(0xFFA98745),
    primarySoft: Color(0xFFF3EBDD),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF626262),
    text: Color(0xFF1B1B1B),
    muted: Color(0xFF777777),
    border: Color(0xFFE4E1DA),
    success: Color(0xFF42A879),
    warning: Color(0xFFD6A34C),
    error: Color(0xFFD96B65),
    info: Color(0xFF719BCB),
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? elevated,
    Color? primary,
    Color? primarySoft,
    Color? onPrimary,
    Color? secondary,
    Color? text,
    Color? muted,
    Color? border,
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      elevated: elevated ?? this.elevated,
      primary: primary ?? this.primary,
      primarySoft: primarySoft ?? this.primarySoft,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      border: border ?? this.border,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      info: info ?? this.info,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.dark;
}
