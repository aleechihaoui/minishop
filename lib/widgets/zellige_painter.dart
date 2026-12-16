import 'dart:math';

import 'package:flutter/material.dart';

// Motif zellige : des étoiles à 8 branches dessinées en traits fins
class ZelligePainter extends CustomPainter {
  final Color color;
  final double taille; // taille d'un carreau

  final double progress; // 0 à 1 : part du motif déjà tracée

  const ZelligePainter({
    required this.color,
    this.taille = 56,
    this.progress = 1,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final trait = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (double x = 0; x < size.width + taille; x += taille) {
      for (double y = 0; y < size.height + taille; y += taille) {
        _tracer(canvas, _etoile(Offset(x, y), taille / 2), trait);
        // petit losange entre les étoiles
        _tracer(
          canvas,
          _losange(Offset(x + taille / 2, y + taille / 2), taille / 8),
          trait,
        );
      }
    }
  }

  // Dessine le chemin entier, ou seulement son début
  void _tracer(Canvas canvas, Path path, Paint trait) {
    if (progress >= 1) {
      canvas.drawPath(path, trait);
      return;
    }
    for (final m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * progress), trait);
    }
  }

  // 16 sommets : on alterne grand rayon et petit rayon
  Path _etoile(Offset centre, double rayon) {
    final path = Path();
    for (var i = 0; i < 16; i++) {
      final r = i.isEven ? rayon : rayon * 0.62;
      final angle = i * pi / 8;
      final point = centre + Offset(cos(angle) * r, sin(angle) * r);
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  Path _losange(Offset c, double r) => Path()
    ..moveTo(c.dx, c.dy - r)
    ..lineTo(c.dx + r, c.dy)
    ..lineTo(c.dx, c.dy + r)
    ..lineTo(c.dx - r, c.dy)
    ..close();

  @override
  bool shouldRepaint(ZelligePainter old) =>
      old.color != color || old.taille != taille || old.progress != progress;
}

// Fond zellige à placer derrière n'importe quel widget
class ZelligeBackground extends StatelessWidget {
  final Widget child;
  final Color? color;
  final double opacity;

  const ZelligeBackground({
    super.key,
    required this.child,
    this.color,
    this.opacity = 0.12,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return ClipRect(
      child: CustomPaint(
        painter: ZelligePainter(color: c.withValues(alpha: opacity)),
        child: child,
      ),
    );
  }
}
