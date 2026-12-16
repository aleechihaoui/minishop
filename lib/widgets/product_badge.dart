import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../utils/flash_sale.dart';

// Petite étiquette colorée posée sur une image
class ProductBadge extends StatelessWidget {
  final String label;
  final Color color;

  const ProductBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: AppColors.blanc, fontWeight: FontWeight.w700),
      ),
    );
  }
}

// Les badges d'un produit : promo, stock faible, rupture
class ProductBadges extends StatelessWidget {
  final Product product;

  const ProductBadges({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        if (flashIds(DateTime.now()).contains(product.id))
          const ProductBadge(label: '⚡ Flash', color: AppColors.terracotta)
        else if (product.discountPercent > 0)
          ProductBadge(
            label: '-${product.discountPercent} %',
            color: AppColors.terracotta,
          ),
        if (product.lowStock)
          ProductBadge(
            label: 'Plus que ${product.stock} !',
            color: AppColors.olive,
          ),
        if (!product.inStock)
          const ProductBadge(label: 'Épuisé', color: AppColors.rupture),
      ],
    );
  }
}
