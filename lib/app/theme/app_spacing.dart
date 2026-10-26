import 'package:flutter/material.dart';

/// 8-point spacing scale.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;

  /// Horizontal page gutter used by every screen.
  static const double page = 16;

  static const pagePadding = EdgeInsets.symmetric(horizontal: page);
}

abstract final class AppRadius {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 14;
  static const double lg = 16;
  static const double xl = 20;
  static const double pill = 100;

  static final card = BorderRadius.circular(lg);
  static final cardLarge = BorderRadius.circular(xl);
  static final field = BorderRadius.circular(md);
  static final chip = BorderRadius.circular(pill);
}

abstract final class AppDurations {
  static const fast = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 450);
}
