import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/app_colors.dart';
import 'zellige_painter.dart';

// Retourne l'icône qui correspond à la catégorie
IconData iconForCategory(String category) {
  switch (category) {
    case 'artisanat':
      return Icons.shopping_basket_outlined;
    case 'poterie':
      return Icons.emoji_food_beverage_outlined;
    case 'textile':
      return Icons.checkroom_outlined;
    case 'terroir':
      return Icons.eco_outlined;
    case 'épices':
      return Icons.local_fire_department_outlined;
    case 'parfums':
      return Icons.local_florist_outlined;
    case 'douceurs':
      return Icons.cake_outlined;
    default:
      return Icons.shopping_bag_outlined;
  }
}

// Photo du produit, ou illustration si la photo n'existe pas
class ProductImage extends StatelessWidget {
  final Product product;

  const ProductImage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/product_${product.id}.jpg',
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) =>
          CategoryArtwork(category: product.category),
    );
  }
}

// Illustration : dégradé de la catégorie + zellige + icône
class CategoryArtwork extends StatelessWidget {
  final String category;

  const CategoryArtwork({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.categorie(category),
        ),
      ),
      child: ZelligeBackground(
        color: AppColors.blanc,
        opacity: 0.20,
        child: LayoutBuilder(
          builder: (context, box) => Center(
            child: Icon(
              iconForCategory(category),
              size: box.biggest.shortestSide * 0.42,
              color: AppColors.blanc,
            ),
          ),
        ),
      ),
    );
  }
}
