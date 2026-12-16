import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../store.dart';
import '../theme/app_colors.dart';

// Bouton cœur : il grossit et lance des particules quand on aime
class FavoriteButton extends StatefulWidget {
  final int productId;

  const FavoriteButton({super.key, required this.productId});

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.lightImpact();
    store.toggleFavorite(widget.productId);
    if (store.isFavorite(widget.productId)) controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final favori = store.isFavorite(widget.productId);
        return AnimatedBuilder(
          animation: controller,
          builder: (context, child) => CustomPaint(
            foregroundPainter: _BurstPainter(controller.value),
            // sin : grossit puis revient à la taille normale
            child: Transform.scale(
              scale: 1 + 0.35 * sin(controller.value * pi),
              child: child,
            ),
          ),
          child: IconButton(
            tooltip: favori ? 'Retirer des favoris' : 'Ajouter aux favoris',
            style: IconButton.styleFrom(
              backgroundColor: colors.surfaceContainer.withValues(alpha: 0.9),
            ),
            icon: Icon(
              favori ? Icons.favorite : Icons.favorite_border,
              size: 20,
              color: favori ? AppColors.terracotta : colors.onSurface,
            ),
            onPressed: _toggle,
          ),
        );
      },
    );
  }
}

// 8 petits points qui s'éloignent du centre en s'effaçant
class _BurstPainter extends CustomPainter {
  final double t;

  const _BurstPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0 || t == 1) return;
    final centre = size.center(Offset.zero);

    for (var i = 0; i < 8; i++) {
      final angle = i * pi / 4;
      final point = centre + Offset(cos(angle), sin(angle)) * (12 + 18 * t);
      final couleur = i.isEven ? AppColors.terracotta : AppColors.or;
      canvas.drawCircle(
        point,
        3.5 * (1 - t),
        Paint()..color = couleur.withValues(alpha: 1 - t),
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}
