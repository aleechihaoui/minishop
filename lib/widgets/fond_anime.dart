import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'zellige_painter.dart';

class FondAnime extends StatefulWidget {
  final Widget child;

  const FondAnime({super.key, required this.child});

  @override
  State<FondAnime> createState() => _FondAnimeState();
}

class _FondAnimeState extends State<FondAnime>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(); // recommence sans fin
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: Stack(
        children: [
          // le motif, un peu plus grand que l'écran
          Positioned(
            top: -56,
            left: -56,
            right: 0,
            bottom: 0,
            child: AnimatedBuilder(
              animation: controller,
              builder: (context, child) => Transform.translate(
                // 56 = la taille d'un carreau : la boucle ne saute pas
                offset: Offset(controller.value * 56, controller.value * 56),
                child: child,
              ),
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: ZelligePainter(
                    color: AppColors.or.withValues(alpha: 0.12),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(child: widget.child),
        ],
      ),
    );
  }
}