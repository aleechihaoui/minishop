import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_transitions.dart';
import 'app_typography.dart';

// Construit le thème clair et le thème sombre
abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final sombre = brightness == Brightness.dark;
    final fond = sombre ? AppColors.nuit : AppColors.chaux;
    final carte = sombre ? AppColors.nuitCarte : AppColors.papier;
    final texte = sombre ? AppColors.chaux : AppColors.encre;

    final colors =
        ColorScheme.fromSeed(
          seedColor: AppColors.bleu,
          brightness: brightness,
        ).copyWith(
          primary: sombre ? AppColors.or : AppColors.bleu,
          onPrimary: sombre ? AppColors.nuit : AppColors.blanc,
          secondary: AppColors.rouge,
          onSecondary: AppColors.blanc,
          outline: sombre
              ? AppColors.or.withValues(alpha: 0.5)
              : AppColors.sepia,
          outlineVariant: AppColors.sepia.withValues(alpha: 0.35),
          onSurfaceVariant: sombre
              ? AppColors.chaux.withValues(alpha: 0.7)
              : AppColors.sepia,
          tertiary: sombre ? AppColors.oliveClair : AppColors.olive,
          onTertiary: AppColors.blanc,
          surface: fond,
          onSurface: texte,
          surfaceContainer: carte,
        );

    final base = ThemeData(colorScheme: colors, useMaterial3: true);
    final textTheme = AppTypography.textTheme(base.textTheme)
        .apply(bodyColor: texte, displayColor: texte);

    return base.copyWith(
      scaffoldBackgroundColor: fond,
      dividerColor: AppColors.sepia.withValues(alpha: 0.3),
      chipTheme: ChipThemeData(
        backgroundColor: carte,
        side: BorderSide(color: AppColors.sepia.withValues(alpha: 0.45)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.s),
        ),
      ),
      textTheme: textTheme,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: const FadeSlideTransitions(),
        },
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: fond,
        surfaceTintColor: Colors.transparent,
      ),
      appBarTheme: AppBarTheme(
        // fin filet sous la barre, comme sur une lettre
        shape: Border(
          bottom: BorderSide(color: AppColors.sepia.withValues(alpha: 0.35)),
        ),
        backgroundColor: fond,
        foregroundColor: texte,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: texte,
          fontSize: 24,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: carte,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
