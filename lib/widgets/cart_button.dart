import 'package:flutter/material.dart';

import '../screens/cart_screen.dart';
import '../store.dart';
import '../theme/app_colors.dart';

// Icône panier avec un badge qui rebondit
class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final count = store.cartCount;
        return IconButton(
          tooltip: 'Mon panier',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CartScreen()),
          ),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.shopping_bag_outlined),
              if (count > 0)
                PositionedDirectional(
                  top: -6,
                  end: -8,
                  // la clé change avec le nombre : l'animation rejoue
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(count),
                    tween: Tween(begin: 0.6, end: 1),
                    duration: const Duration(milliseconds: 1100),
                    // attend l'arrivée de l'article avant de rebondir
                    curve: const Interval(0.55, 1, curve: Curves.elasticOut),
                    builder: (context, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: CircleAvatar(
                      radius: 9,
                      backgroundColor: AppColors.terracotta,
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.blanc,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
