import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/regions.dart';

import '../models/product.dart';
import '../store.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';
import '../widgets/arch_clipper.dart';
import '../widgets/cart_button.dart';
import '../widgets/category_chip.dart';
import '../widgets/fly_to_cart.dart';
import '../widgets/postal.dart';
import '../widgets/favorite_button.dart';
import '../widgets/price_text.dart';
import '../widgets/product_badge.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_stars.dart';
import '../widgets/review_section.dart';
import '../widgets/zellige_painter.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final String heroTag;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.heroTag,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  // clés pour connaître la position du bouton et du panier
  final buttonKey = GlobalKey();
  final cartKey = GlobalKey();

  Product get product => widget.product;

  void _addToCart() {
    if (!store.addToCart(product)) return;
    HapticFeedback.mediumImpact();
    flyToCart(context, product, from: buttonKey, to: cartKey);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryLabel(product.category)),
        actions: [
          FavoriteButton(productId: product.id),
          CartButton(key: cartKey),
          const SizedBox(width: AppSpacing.s),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          // image en arche sur fond zellige
          ZelligeBackground(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxl,
                vertical: AppSpacing.l,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: AspectRatio(
                    aspectRatio: 0.82,
                    child: Hero(
                      tag: widget.heroTag,
                      child: ClipPath(
                        clipper: const ArchClipper(),
                        child: ProductImage(product: product),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PosteLabel(
                            product.origin,
                            arabic: arabicName(product.origin),
                          ),
                          const SizedBox(height: AppSpacing.s),
                          ProductBadges(product: product),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            product.title,
                            style: AppTypography.affiche(
                              size: 30,
                              color: theme.colorScheme.onSurface,
                            ).copyWith(height: 1.15),
                          ),
                          const SizedBox(height: AppSpacing.s),
                          Text(
                            'Fait main par ${product.artisan}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Postmark(
                      top: product.origin,
                      bottom: 'Tunisie',
                      size: 76,
                      color: AppColors.rouge.withValues(alpha: 0.7),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.m),
                const DoubleRule(),
                const SizedBox(height: AppSpacing.m),
                PriceText(product: product, large: true),
                const SizedBox(height: AppSpacing.s),
                ListenableBuilder(
                  listenable: store,
                  builder: (context, _) =>
                      RatingStars(rating: store.ratingOf(product)),
                ),
                const SizedBox(height: AppSpacing.s),
                Text(
                  product.inStock
                      ? 'En stock (${product.stock})'
                      : 'Rupture de stock',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: product.inStock
                        ? theme.colorScheme.tertiary
                        : theme.colorScheme.error,
                  ),
                ),
                const SizedBox(height: AppSpacing.l),
                Text(product.description, style: theme.textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.l),
                Wrap(
                  spacing: AppSpacing.s,
                  runSpacing: AppSpacing.s,
                  children: [
                    for (final tag in product.tags) Chip(label: Text(tag)),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                ReviewSection(product: product),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          // le bouton se grise quand tout le stock est dans le panier
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) {
              final complet = !store.canAdd(product);
              return FilledButton.icon(
                key: buttonKey,
                icon: const Icon(Icons.add_shopping_cart),
                label: Text(
                  !product.inStock
                      ? 'Épuisé'
                      : complet
                      ? 'Tout le stock est au panier'
                      : 'Ajouter au panier',
                ),
                onPressed: complet ? null : _addToCart,
              );
            },
          ),
        ),
      ),
    );
  }
}
