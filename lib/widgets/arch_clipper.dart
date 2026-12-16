import 'package:flutter/material.dart';

// Découpe en arche, comme les portes de Sidi Bou Saïd
class ArchClipper extends CustomClipper<Path> {
  const ArchClipper();

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final haut = (w * 0.55).clamp(0.0, h * 0.6); // hauteur de l'arc

    return Path()
      ..moveTo(0, h)
      ..lineTo(0, haut)
      // deux courbes qui se rejoignent au sommet
      ..cubicTo(0, haut * 0.35, w * 0.22, 0, w / 2, 0)
      ..cubicTo(w * 0.78, 0, w, haut * 0.35, w, haut)
      ..lineTo(w, h)
      ..close();
  }

  @override
  bool shouldReclip(ArchClipper oldClipper) => false;
}
