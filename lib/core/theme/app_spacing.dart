import 'package:flutter/widgets.dart';

/// 4px spacing system and component metrics from `docs/SPECS.md` section 13.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double screen = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 48;

  static const double buttonHeight = 48;
  static const double inputHeight = 50;
  static const double bottomNavHeight = 68;

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: screen,
  );
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
}

abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double card = 16;
  static const double cardLg = 20;
  static const double sheet = 24;
  static const double pill = 999;

  static final BorderRadius cardBorder = BorderRadius.circular(card);
  static final BorderRadius cardLgBorder = BorderRadius.circular(cardLg);
  static final BorderRadius sheetBorder = const BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
  static final BorderRadius mdBorder = BorderRadius.circular(md);
  static final BorderRadius pillBorder = BorderRadius.circular(pill);
}
