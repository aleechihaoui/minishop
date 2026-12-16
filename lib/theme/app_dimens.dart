import 'package:flutter/material.dart';

import 'app_colors.dart';

// Espacements
abstract final class AppSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

// Rayons des coins
abstract final class AppRadius {
  static const double s = 10;
  static const double m = 16;
  static const double l = 24;
  static const double pill = 100;
}

// Ombres douces
abstract final class AppShadows {
  static List<BoxShadow> soft(BuildContext context) {
    final sombre = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: (sombre ? AppColors.noir : AppColors.bleu).withValues(
          alpha: sombre ? 0.35 : 0.10,
        ),
        blurRadius: 18,
        offset: const Offset(0, 8),
      ),
    ];
  }
}

// Durées des animations
abstract final class AppDurations {
  static const rapide = Duration(milliseconds: 250);
  static const normale = Duration(milliseconds: 450);
}
