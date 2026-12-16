import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import 'product_tile.dart';

// Squelette de chargement avec un reflet qui passe (shimmer fait main)
class ShimmerGrid extends StatefulWidget {
  const ShimmerGrid({super.key});

  @override
  State<ShimmerGrid> createState() => _ShimmerGridState();
}

class _ShimmerGridState extends State<ShimmerGrid>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    final reflet = Color.lerp(base, AppColors.blanc, 0.45)!;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        // le dégradé se déplace de gauche à droite
        shaderCallback: (bounds) => LinearGradient(
          colors: [base, reflet, base],
          stops: const [0.35, 0.5, 0.65],
          begin: Alignment(-3 + 4 * controller.value, -0.3),
          end: Alignment(-1 + 4 * controller.value, 0.3),
        ).createShader(bounds),
        child: child,
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.l),
        gridDelegate: productGridDelegate,
        itemCount: 6,
        itemBuilder: (_, _) => DecoratedBox(
          decoration: BoxDecoration(
            color: base,
            borderRadius: BorderRadius.circular(AppRadius.l),
          ),
        ),
      ),
    );
  }
}
