import 'package:flutter/material.dart';

class AppTokens {
  AppTokens._();

  static const double space2 = 2;
  static const double space4 = 4;
  static const double space6 = 6;
  static const double space8 = 8;
  static const double space10 = 10;
  static const double space12 = 12;
  static const double space14 = 14;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space48 = 48;
  static const double space64 = 64;
  static const double space96 = 96;
  static const double space128 = 128;

  static const double radiusSm = 6;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;
  static const double radiusFull = 9999;

  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double iconXl = 28;

  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationNorm = Duration(milliseconds: 250);
  static const Duration durationSlow = Duration(milliseconds: 400);
  static const Duration durationReveal = Duration(milliseconds: 500);

  // Easing curves
  static const Curve easeOutExpo = Cubic(0.16, 1.0, 0.3, 1.0);
  static const Curve easeOutQuart = Cubic(0.25, 1.0, 0.5, 1.0);
  static const Curve easeInOutQuint = Cubic(0.83, 0.0, 0.17, 1.0);
  static const Curve easeSpring = Cubic(0.34, 1.56, 0.64, 1.0);
  static const Curve easeSmooth = Cubic(0.4, 0.0, 0.2, 1.0);

  static const double maxContentWidth = 900.0;
  static const double largeScreenBreakpoint = 600.0;

  // Shadow definitions
  static List<BoxShadow> shadowXs(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.10),
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
      ];

  static List<BoxShadow> shadowSm(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.15),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> shadowMd(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.20),
          blurRadius: 24,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> shadowLg(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.28),
          blurRadius: 40,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> shadowXl(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.35),
          blurRadius: 64,
          offset: const Offset(0, 16),
        ),
      ];
}
