import 'package:flutter/material.dart';

import '../models/product.dart';
import 'product_image.dart';

// Centre d'un widget à l'écran, retrouvé grâce à sa clé
Offset? _center(GlobalKey key) {
  final box = key.currentContext?.findRenderObject() as RenderBox?;
  return box?.localToGlobal(box.size.center(Offset.zero));
}

// Une pastille du produit "vole" du bouton jusqu'au panier
void flyToCart(
  BuildContext context,
  Product product, {
  required GlobalKey from,
  required GlobalKey to,
}) {
  final depart = _center(from);
  final arrivee = _center(to);
  if (depart == null || arrivee == null) return;

  // l'Overlay dessine par-dessus toute l'application
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
      onEnd: () {
        entry.remove();
        entry.dispose();
      },
      builder: (context, t, child) {
        // trajectoire en cloche : on monte un peu au milieu
        final point =
            Offset.lerp(depart, arrivee, t)! - Offset(0, 120 * 4 * t * (1 - t));
        final taille = 64 - 44 * t;
        return Positioned(
          left: point.dx - taille / 2,
          top: point.dy - taille / 2,
          width: taille,
          height: taille,
          child: child!,
        );
      },
      child: IgnorePointer(
        child: ClipOval(child: ProductImage(product: product)),
      ),
    ),
  );
  Overlay.of(context, rootOverlay: true).insert(entry);
}
