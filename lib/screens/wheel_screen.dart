import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../store.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../utils/cart_utils.dart';

// null = "Retente demain"
const List<String?> _segments = [
  'SOUK10',
  null,
  'JASMIN',
  null,
  'SOUK10',
  null,
];

// Roue de la chance : un tour par jour
class WheelScreen extends StatefulWidget {
  const WheelScreen({super.key});

  @override
  State<WheelScreen> createState() => _WheelScreenState();
}

class _WheelScreenState extends State<WheelScreen>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4500),
  );
  double target = 0; // angle d'arrivée, en tours
  String? result;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _spin() async {
    // le tour est noté tout de suite : fermer l'écran ne le rend pas
    final gagnant = Random().nextInt(_segments.length);
    store.recordSpin();
    final code = _segments[gagnant];
    if (code != null) store.applyPromo(code);

    setState(() {
      result = null;
      // 5 tours complets, puis le segment gagnant sous le repère
      target = 5 + 1 - (gagnant + 0.5) / _segments.length;
    });
    await controller.forward(from: 0);
    if (!mounted) return;
    HapticFeedback.heavyImpact();
    setState(
      () => result = code == null
          ? 'Retente demain !'
          : 'Mabrouk ! Code $code appliqué : ${promoCodes[code]}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // vite au début, puis de plus en plus lentement
    final courbe = CurvedAnimation(
      parent: controller,
      curve: Curves.easeOutQuart,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Roue de la chance')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                const Icon(
                  Icons.arrow_drop_down,
                  size: 56,
                  color: AppColors.terracotta,
                ),
                SizedBox.square(
                  dimension: 260,
                  child: AnimatedBuilder(
                    animation: courbe,
                    builder: (context, child) => Transform.rotate(
                      angle: courbe.value * target * 2 * pi,
                      child: child,
                    ),
                    child: const CustomPaint(painter: _WheelPainter()),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  result ??
                      (store.canSpin
                          ? 'Tentez votre chance !'
                          : controller.isAnimating
                          ? 'La roue tourne…'
                          : 'Revenez demain pour un nouveau tour.'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: store.canSpin ? _spin : null,
                  child: const Text('Tourner la roue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  const _WheelPainter();

  static const couleurs = [
    AppColors.bleu,
    AppColors.terracotta,
    AppColors.olive,
    AppColors.or,
    AppColors.nuit,
    AppColors.terracotta,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final rayon = size.width / 2;
    final part = 2 * pi / _segments.length;

    for (var i = 0; i < _segments.length; i++) {
      // le segment 0 commence en haut
      final debut = -pi / 2 + i * part;
      canvas.drawArc(
        Rect.fromCircle(center: centre, radius: rayon),
        debut,
        part,
        true,
        Paint()..color = couleurs[i],
      );

      final texte = TextPainter(
        text: TextSpan(
          text: _segments[i] ?? 'Demain',
          style: const TextStyle(
            color: AppColors.blanc,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      canvas.translate(centre.dx, centre.dy);
      canvas.rotate(debut + part / 2);
      texte.paint(canvas, Offset(rayon * 0.42, -texte.height / 2));
      canvas.restore();
      texte.dispose();
    }

    canvas.drawCircle(
      centre,
      rayon,
      Paint()
        ..color = AppColors.or
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    canvas.drawCircle(centre, 18, Paint()..color = AppColors.chaux);
  }

  @override
  bool shouldRepaint(_WheelPainter old) => false;
}
