import 'dart:math';

import 'package:flutter/material.dart';

import '../models/order.dart';
import '../models/product.dart';
import '../store.dart';
import '../theme/app_colors.dart';
import '../widgets/postal.dart';
import '../theme/app_dimens.dart';
import 'orders_screen.dart';

// Commande validée : la coche se dessine et les confettis tombent
class ConfirmationScreen extends StatefulWidget {
  final Order order;

  const ConfirmationScreen({super.key, required this.order});

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward();
  late final coche = CurvedAnimation(
    parent: controller,
    curve: const Interval(0, 0.4, curve: Curves.easeInOut),
  );
  late final tampon = CurvedAnimation(
    parent: controller,
    curve: const Interval(0.4, 0.55, curve: Curves.easeIn),
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final order = widget.order;

    return Scaffold(
      body: CustomPaint(
        foregroundPainter: _ConfettiPainter(controller),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  CustomPaint(
                    size: const Size.square(130),
                    painter: _CheckPainter(coche),
                  ),
                  const SizedBox(height: AppSpacing.l),
                  // le cachet "tombe" sur la page, comme un coup de tampon
                  AnimatedBuilder(
                    animation: tampon,
                    builder: (context, child) => Opacity(
                      opacity: tampon.value.clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: 2 - tampon.value,
                        child: child,
                      ),
                    ),
                    child: Postmark(
                      top: 'Expédié',
                      bottom: order.number,
                      size: 96,
                      waves: true,
                      color: AppColors.rouge.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.l),
                  Text('Yaishek !', style: theme.textTheme.displaySmall),
                  const SizedBox(height: AppSpacing.s),
                  Text(
                    'Commande ${order.number} confirmée.\n'
                    'À payer à la livraison : ${formatPrice(order.total)}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  FilledButton(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const OrdersScreen()),
                    ),
                    child: const Text('Suivre ma commande'),
                  ),
                  const SizedBox(height: AppSpacing.s),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      store.goToTab(0);
                    },
                    child: const Text('Retour à l\'accueil'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Un cercle puis une coche, tracés progressivement
class _CheckPainter extends CustomPainter {
  final Animation<double> progress;

  _CheckPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final trait = Paint()
      ..color = AppColors.olive
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final w = size.width;

    final dessin = Path()
      ..addArc(Offset.zero & size, -pi / 2, 2 * pi)
      ..moveTo(w * 0.28, w * 0.52)
      ..lineTo(w * 0.44, w * 0.68)
      ..lineTo(w * 0.74, w * 0.36);

    // le cercle d'abord (0 à 0,6), puis la coche (0,6 à 1)
    final parts = dessin.computeMetrics().toList();
    final cercle = (progress.value / 0.6).clamp(0.0, 1.0);
    final v = ((progress.value - 0.6) / 0.4).clamp(0.0, 1.0);
    canvas.drawPath(parts[0].extractPath(0, parts[0].length * cercle), trait);
    canvas.drawPath(parts[1].extractPath(0, parts[1].length * v), trait);
  }

  @override
  bool shouldRepaint(_CheckPainter old) => false;
}

// Des petits rectangles qui tombent en tournant
class _ConfettiPainter extends CustomPainter {
  final Animation<double> progress;

  _ConfettiPainter(this.progress) : super(repaint: progress);

  static const couleurs = [
    AppColors.bleu,
    AppColors.rouge,
    AppColors.terracotta,
    AppColors.or,
    AppColors.olive,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t >= 1) return;
    final hasard = Random(7); // même graine : mêmes confettis à chaque image

    for (var i = 0; i < 80; i++) {
      final x = hasard.nextDouble() * size.width;
      final depart = -hasard.nextDouble() * size.height * 0.5;
      final vitesse = size.height * (0.9 + hasard.nextDouble());
      final rotation = hasard.nextDouble() * 12;

      canvas.save();
      canvas.translate(x + sin(t * 8 + i) * 14, depart + vitesse * t);
      canvas.rotate(rotation * t);
      canvas.drawRect(
        const Rect.fromLTWH(-4, -6, 8, 12),
        Paint()..color = couleurs[i % couleurs.length],
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}
