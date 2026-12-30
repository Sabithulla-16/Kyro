import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static const String sansFamily = 'Inter';
  static const String monoFamily = 'JetBrainsMono';

  static TextTheme textTheme(AppPalette p) => TextTheme(
    displaySmall: TextStyle(
      fontFamily: sansFamily,
      fontSize: 28,
      height: 1.2,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.6,
      color: p.text,
    ),
    headlineSmall: TextStyle(
      fontFamily: sansFamily,
      fontSize: 22,
      height: 1.25,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.35,
      color: p.text,
    ),
    titleMedium: TextStyle(
      fontFamily: sansFamily,
      fontSize: 16,
      height: 1.35,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.1,
      color: p.text,
    ),
    titleSmall: TextStyle(
      fontFamily: sansFamily,
      fontSize: 14,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: p.text,
    ),
    bodyMedium: TextStyle(
      fontFamily: sansFamily,
      fontSize: 14,
      height: 1.45,
      fontWeight: FontWeight.w400,
      color: p.text,
    ),
    bodySmall: TextStyle(
      fontFamily: sansFamily,
      fontSize: 12,
      height: 1.4,
      fontWeight: FontWeight.w400,
      color: p.secondary,
    ),
    labelLarge: TextStyle(
      fontFamily: sansFamily,
      fontSize: 14,
      height: 1.2,
      fontWeight: FontWeight.w600,
      color: p.text,
    ),
    labelMedium: TextStyle(
      fontFamily: sansFamily,
      fontSize: 12,
      height: 1.2,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.15,
      color: p.secondary,
    ),
    labelSmall: TextStyle(
      fontFamily: sansFamily,
      fontSize: 11,
      height: 1.25,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.25,
      color: p.muted,
    ),
  );

  static TextStyle mono(
    BuildContext context, {
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
  }) {
    final p = context.palette;
    return TextStyle(
      fontFamily: monoFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1.35,
      color: color ?? p.text,
    );
  }
}
