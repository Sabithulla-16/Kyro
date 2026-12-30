import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Single source of truth for every icon in LocalMind (Lucide family only).
/// Consistent sizing constants follow `docs/SPECS.md` §13 (20–24 px).
abstract final class AppIcons {
  // Standard icon sizes
  static const double sm = 16;
  static const double md = 20;
  static const double lg = 22;
  static const double xl = 24;

  // Navigation & shell
  static const IconData explore = LucideIcons.compass;
  static const IconData chat = LucideIcons.messageSquare;
  static const IconData downloads = LucideIcons.download;
  static const IconData settings = LucideIcons.settings;
  static const IconData menu = LucideIcons.menu;
  static const IconData search = LucideIcons.search;
  static const IconData close = LucideIcons.x;
  static const IconData chevronRight = LucideIcons.chevronRight;
  static const IconData chevronDown = LucideIcons.chevronDown;
  static const IconData arrowRight = LucideIcons.arrowRight;
  static const IconData send = LucideIcons.arrowUp;
  static const IconData stop = LucideIcons.square;
  static const IconData newChat = LucideIcons.squarePen;
  static const IconData more = LucideIcons.ellipsisVertical;

  // Brand / hardware / model
  static const IconData cpu = LucideIcons.cpu;
  static const IconData layers = LucideIcons.layers;
  static const IconData hardDrive = LucideIcons.hardDrive;
  static const IconData database = LucideIcons.database;
  static const IconData gauge = LucideIcons.gauge;
  static const IconData sliders = LucideIcons.slidersHorizontal;
  static const IconData hub = LucideIcons.network;
  static const IconData code = LucideIcons.codeXml;
  static const IconData sparkles = LucideIcons.sparkles;
  static const IconData lightbulb = LucideIcons.lightbulb;
  static const IconData fileText = LucideIcons.fileText;

  // Status / security / privacy
  static const IconData wifiOff = LucideIcons.wifiOff;
  static const IconData lock = LucideIcons.lock;
  static const IconData shield = LucideIcons.shieldCheck;
  static const IconData key = LucideIcons.keyRound;
  static const IconData info = LucideIcons.info;
  static const IconData warning = LucideIcons.triangleAlert;
  static const IconData error = LucideIcons.circleAlert;
  static const IconData check = LucideIcons.check;
  static const IconData checkCircle = LucideIcons.circleCheck;
  static const IconData circle = LucideIcons.circle;
  static const IconData block = LucideIcons.ban;
  static const IconData bug = LucideIcons.bug;

  // Actions
  static const IconData play = LucideIcons.play;
  static const IconData pause = LucideIcons.pause;
  static const IconData refresh = LucideIcons.refreshCw;
  static const IconData copy = LucideIcons.copy;
  static const IconData share = LucideIcons.share2;
  static const IconData trash = LucideIcons.trash2;
  static const IconData pin = LucideIcons.pin;
  static const IconData heart = LucideIcons.heart;
  static const IconData clean = LucideIcons.brushCleaning;
  static const IconData folder = LucideIcons.folder;
  static const IconData inbox = LucideIcons.inbox;
  static const IconData eye = LucideIcons.eye;
  static const IconData image = LucideIcons.image;
  static const IconData imagePlus = LucideIcons.imagePlus;
  static const IconData imageOff = LucideIcons.imageOff;
  static const IconData camera = LucideIcons.camera;
  static const IconData sun = LucideIcons.sun;
  static const IconData moon = LucideIcons.moon;
  static const IconData monitor = LucideIcons.smartphone;
  static const IconData dot = LucideIcons.dot;
}
