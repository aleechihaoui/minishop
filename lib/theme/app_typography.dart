import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Polices : Playfair Display (titres), Poppins (texte), Amiri (arabe),
// Cinzel (petites capitales des timbres : « AIR MAIL · TUNISIE »)
abstract final class AppTypography {
  // Les tests mettent false : ils n'ont pas accès à Internet
  static bool useGoogleFonts = true;

  static TextTheme textTheme(TextTheme base) {
    TextStyle? titre(TextStyle? s) {
      final gras = s?.copyWith(fontWeight: FontWeight.w700);
      return useGoogleFonts
          ? GoogleFonts.playfairDisplay(textStyle: gras)
          : gras;
    }

    final texte = useGoogleFonts ? GoogleFonts.poppinsTextTheme(base) : base;
    return texte.copyWith(
      displaySmall: titre(base.displaySmall),
      headlineMedium: titre(base.headlineMedium),
      headlineSmall: titre(base.headlineSmall),
      titleLarge: titre(base.titleLarge),
    );
  }

  static TextStyle arabe({double? size, Color? color}) {
    final style = TextStyle(
      fontSize: size,
      color: color,
      fontWeight: FontWeight.w700,
    );
    return useGoogleFonts ? GoogleFonts.amiri(textStyle: style) : style;
  }

  // Petites capitales espacées, comme sur les timbres
  static TextStyle poste({double size = 11, Color? color}) {
    final style = TextStyle(
      fontSize: size,
      color: color,
      fontWeight: FontWeight.w700,
      letterSpacing: size * 0.22,
      height: 1.2,
    );
    return useGoogleFonts ? GoogleFonts.cinzel(textStyle: style) : style;
  }

  // Grand titre de timbre (nom de ville, de produit…)
  static TextStyle affiche({double size = 40, Color? color}) {
    final style = TextStyle(
      fontSize: size,
      color: color,
      fontWeight: FontWeight.w700,
      height: 1,
      letterSpacing: size * 0.02,
    );
    return useGoogleFonts
        ? GoogleFonts.playfairDisplay(textStyle: style)
        : style;
  }
}
