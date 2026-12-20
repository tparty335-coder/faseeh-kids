import 'package:flutter/material.dart';

/// Centralized spacing tokens (4dp grid) for consistent responsive rhythm.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;

  static const EdgeInsets cardCompact = EdgeInsets.all(md);
  static const EdgeInsets card = EdgeInsets.all(lg);
  static const EdgeInsets button =
      EdgeInsets.symmetric(horizontal: xxxl, vertical: lg);
}

/// Centralized corner radius tokens used across cards, pills, and buttons.
class AppRadii {
  AppRadii._();

  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double pill = 99.0;

  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get xlAll => BorderRadius.circular(xl);
  static BorderRadius get xxlAll => BorderRadius.circular(xxl);
}

/// Canonical micro-interaction animation durations.
class AppDurations {
  AppDurations._();

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 420);
}
