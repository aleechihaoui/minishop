import 'dart:ui';

import 'package:flutter/material.dart';

// Barre de navigation floutée avec icône active animée
class SoukNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelected;

  const SoukNavBar({super.key, required this.index, required this.onSelected});

  // L'icône active "rebondit" quand on la choisit
  NavigationDestination _destination(
    String label,
    IconData icon,
    IconData selectedIcon,
  ) {
    return NavigationDestination(
      label: label,
      icon: Icon(icon),
      selectedIcon: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.6, end: 1),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Icon(selectedIcon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18), // effet verre
        child: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: onSelected,
          backgroundColor: colors.surfaceContainer.withValues(alpha: 0.75),
          indicatorColor: colors.primary.withValues(alpha: 0.16),
          destinations: [
            _destination('Accueil', Icons.home_outlined, Icons.home_rounded),
            _destination(
              'Boutique',
              Icons.storefront_outlined,
              Icons.storefront,
            ),
            _destination(
              'Box',
              Icons.card_giftcard_outlined,
              Icons.card_giftcard,
            ),
            _destination('Favoris', Icons.favorite_border, Icons.favorite),
            _destination('Compte', Icons.person_outline, Icons.person),
          ],
        ),
      ),
    );
  }
}
