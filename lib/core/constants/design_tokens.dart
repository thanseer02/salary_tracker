import 'package:flutter/animation.dart';

/// 8pt spacing grid (8, 16, 24, 32) with 4pt half-step for tight inline gaps.
class AppSpacing {
  const AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 40;

  static const double buttonHeight = 52;
  static const double minTouchTarget = 48;

  /// Bottom clearance so scrollable content never hides behind the floating glass navbar.
  static const double navBarClearance = 104;
}

class AppRadius {
  const AppRadius._();

  static const double sm = 8;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;
  static const double pill = 999;
}

class AppDurations {
  const AppDurations._();

  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 300);
  static const Duration chart = Duration(milliseconds: 500);
}

class AppCurves {
  const AppCurves._();

  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve easeInOut = Curves.easeInOut;
  static const Curve standard = Curves.fastOutSlowIn;
}
