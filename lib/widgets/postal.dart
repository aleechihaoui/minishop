import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

// Éléments "Poste tunisienne" : timbre dentelé, cachet, grain du papier.

// Découpe des bords dentelés d'un timbre : des demi-cercles retirés le
// long des côtés choisis.
class PerforatedClipper extends CustomClipper<Path> {
  final double hole; // rayon d'un trou
  final double step; // distance entre deux trous
  final bool top, bottom, left, right;

  const PerforatedClipper({
    this.hole = 4,
    this.step = 13,
    this.top = true,
    this.bottom = true,
    this.left = true,
    this.right = true,
  });

  const PerforatedClipper.bottomOnly({this.hole = 5, this.step = 16})
    : top = false,
      bottom = true,
      left = false,
      right = false;

  @override
  Path getClip(Size size) {
    final trous = Path();

    // trous centrés le long d'un côté
    void cote(Offset debut, Offset fin) {
      final longueur = (fin - debut).distance;
      final n = max(1, (longueur / step).floor());
      final marge = (longueur - (n - 1) * step) / 2;
      final dir = (fin - debut) / longueur;
      for (var i = 0; i < n; i++) {
        trous.addOval(
          Rect.fromCircle(
            center: debut + dir * (marge + i * step),
            radius: hole,
          ),
        );
      }
    }

    final w = size.width, h = size.height;
    if (top) cote(Offset.zero, Offset(w, 0));
    if (bottom) cote(Offset(0, h), Offset(w, h));
    if (left) cote(Offset.zero, Offset(0, h));
    if (right) cote(Offset(w, 0), Offset(w, h));

    return Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      trous,
    );
  }

  @override
  bool shouldReclip(PerforatedClipper old) =>
      old.hole != hole ||
      old.step != step ||
      old.top != top ||
      old.bottom != bottom ||
      old.left != left ||
      old.right != right;
}

// Ombre qui suit exactement la forme dentelée
class _ClipShadowPainter extends CustomPainter {
  final CustomClipper<Path> clipper;
  final Color color;

  _ClipShadowPainter(this.clipper, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawShadow(clipper.getClip(size), color, 3, false);
  }

  @override
  bool shouldRepaint(_ClipShadowPainter old) => old.color != color;
}

// Un timbre : papier dentelé, puis un fin cadre d'encre autour du contenu
class Stamp extends StatelessWidget {
  final Widget child;
  final double padding; // papier visible entre la dentelure et le cadre
  final Color? paper;
  final bool frame;

  const Stamp({
    super.key,
    required this.child,
    this.padding = 7,
    this.paper,
    this.frame = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sombre = theme.brightness == Brightness.dark;
    final fond = paper ?? theme.colorScheme.surfaceContainer;
    final encre = sombre ? AppColors.or : AppColors.encre;
    const clipper = PerforatedClipper();

    return CustomPaint(
      painter: _ClipShadowPainter(
        clipper,
        AppColors.noir.withValues(alpha: sombre ? 0.6 : 0.35),
      ),
      child: ClipPath(
        clipper: clipper,
        child: ColoredBox(
          color: fond,
          child: PaperGrain(
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: frame
                  ? DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: encre.withValues(alpha: 0.55),
                          width: 1,
                        ),
                      ),
                      child: child,
                    )
                  : child,
            ),
          ),
        ),
      ),
    );
  }
}

// Grain de papier ancien : de petites taches à peine visibles
class PaperGrain extends StatelessWidget {
  final Widget child;
  final double opacity;

  const PaperGrain({super.key, required this.child, this.opacity = 0.07});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _GrainPainter(
        AppColors.sepia.withValues(alpha: opacity),
      ),
      child: child,
    );
  }
}

class _GrainPainter extends CustomPainter {
  final Color color;

  _GrainPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final hasard = Random(7); // même grain à chaque dessin
    final paint = Paint()..color = color;
    final n = min(450, (size.width * size.height / 160).round());
    for (var i = 0; i < n; i++) {
      canvas.drawCircle(
        Offset(
          hasard.nextDouble() * size.width,
          hasard.nextDouble() * size.height,
        ),
        hasard.nextDouble() * 0.9 + 0.2,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_GrainPainter old) => old.color != color;
}

// Date du jour façon cachet : 16·12·2026
String postmarkDate([DateTime? date]) {
  final d = date ?? DateTime.now();
  String deux(int n) => n.toString().padLeft(2, '0');
  return '${deux(d.day)}·${deux(d.month)}·${d.year}';
}

// Cachet de la poste : double cercle, texte en arc, date au centre,
// et (option) les ondulations d'oblitération
class Postmark extends StatelessWidget {
  final String top;
  final String bottom;
  final String? center;
  final double size;
  final Color? color;
  final bool waves;
  final double angle; // léger penché, comme un vrai coup de tampon

  const Postmark({
    super.key,
    required this.top,
    required this.bottom,
    this.center,
    this.size = 86,
    this.color,
    this.waves = false,
    this.angle = -0.18,
  });

  @override
  Widget build(BuildContext context) {
    final sombre = Theme.of(context).brightness == Brightness.dark;
    final c =
        color ??
        (sombre ? AppColors.or : AppColors.encre).withValues(alpha: 0.75);

    return ExcludeSemantics(
      child: Transform.rotate(
        angle: angle,
        child: CustomPaint(
          size: Size(waves ? size * 2.1 : size, size),
          painter: _PostmarkPainter(
            top: top.toUpperCase(),
            bottom: bottom.toUpperCase(),
            center: center ?? postmarkDate(),
            color: c,
            waves: waves,
            fontSize: size * 0.105,
          ),
        ),
      ),
    );
  }
}

class _PostmarkPainter extends CustomPainter {
  final String top, bottom, center;
  final Color color;
  final bool waves;
  final double fontSize;

  _PostmarkPainter({
    required this.top,
    required this.bottom,
    required this.center,
    required this.color,
    required this.waves,
    required this.fontSize,
  });

  TextPainter _lettre(String s, {double? taille}) => TextPainter(
    text: TextSpan(
      text: s,
      style: AppTypography.poste(
        size: taille ?? fontSize,
        color: color,
      ).copyWith(letterSpacing: 0),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  // Écrit un texte le long du cercle (en haut ou en bas)
  void _arc(Canvas canvas, Offset c, double r, String texte, bool enHaut) {
    final lettres = [for (final ch in texte.split('')) _lettre(ch)];
    final espace = fontSize * 0.18;
    final total = lettres.fold(0.0, (s, l) => s + l.width + espace) - espace;
    var a = enHaut ? -pi / 2 - total / r / 2 : pi / 2 + total / r / 2;

    for (final l in lettres) {
      final pas = (l.width + espace) / r;
      final milieu = enHaut ? a + l.width / 2 / r : a - l.width / 2 / r;
      canvas.save();
      canvas.translate(c.dx + cos(milieu) * r, c.dy + sin(milieu) * r);
      canvas.rotate(enHaut ? milieu + pi / 2 : milieu - pi / 2);
      l.paint(canvas, Offset(-l.width / 2, -l.height / 2));
      canvas.restore();
      a = enHaut ? a + pas : a - pas;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.height;
    final c = Offset(d / 2, d / 2);
    final trait = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = d * 0.025;

    canvas.drawCircle(c, d / 2 - trait.strokeWidth, trait);
    canvas.drawCircle(c, d * 0.30, trait..strokeWidth = d * 0.015);

    final rTexte = d * 0.39;
    _arc(canvas, c, rTexte, top, true);
    _arc(canvas, c, rTexte, bottom, false);

    final milieu = _lettre(center, taille: fontSize * 0.95);
    milieu.paint(canvas, c - Offset(milieu.width / 2, milieu.height / 2));

    // petites étoiles entre le texte du haut et du bas
    for (final cote in [-1, 1]) {
      final p = c + Offset(cote * rTexte, 0);
      canvas.drawCircle(p, d * 0.018, Paint()..color = color);
    }

    if (waves) {
      final onde = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = d * 0.02;
      for (var i = 0; i < 4; i++) {
        final y = d * (0.28 + i * 0.15);
        final path = Path()..moveTo(d * 0.95, y);
        for (var x = d * 0.95; x < size.width; x += d * 0.2) {
          path.quadraticBezierTo(x + d * 0.05, y - d * 0.05, x + d * 0.1, y);
          path.quadraticBezierTo(x + d * 0.15, y + d * 0.05, x + d * 0.2, y);
        }
        canvas.drawPath(path, onde);
      }
    }
  }

  @override
  bool shouldRepaint(_PostmarkPainter old) =>
      old.top != top ||
      old.bottom != bottom ||
      old.center != center ||
      old.color != color ||
      old.waves != waves;
}

// Ligne en petites capitales façon timbre : « AIR MAIL · بريد جوي »
class PosteLabel extends StatelessWidget {
  final String text;
  final String? arabic;
  final Color? color;
  final double size;

  const PosteLabel(
    this.text, {
    super.key,
    this.arabic,
    this.color,
    this.size = 11,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c =
        color ??
        (theme.brightness == Brightness.dark ? AppColors.or : AppColors.sepia);
    final ar = arabic;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            text.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.poste(size: size, color: c),
          ),
        ),
        if (ar != null) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: size * 0.6),
            child: Text(
              '·',
              style: AppTypography.poste(size: size, color: c),
            ),
          ),
          Text(
            ar,
            textDirection: TextDirection.rtl,
            style: AppTypography.arabe(size: size * 1.35, color: c),
          ),
        ],
      ],
    );
  }
}

// Double filet d'encre (épais + fin), comme le cadre d'un timbre
class DoubleRule extends StatelessWidget {
  final Color? color;

  const DoubleRule({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final sombre = Theme.of(context).brightness == Brightness.dark;
    final c = color ?? (sombre ? AppColors.or : AppColors.encre);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(height: 2, color: c.withValues(alpha: 0.8)),
        const SizedBox(height: 2),
        Container(height: 0.8, color: c.withValues(alpha: 0.6)),
      ],
    );
  }
}
