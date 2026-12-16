import 'package:flutter/material.dart';

import '../models/product.dart';
import '../screens/product_detail_screen.dart';
import '../store.dart';
import '../theme/app_dimens.dart';
import 'favorite_button.dart';
import 'postal.dart';
import 'price_text.dart';
import 'product_badge.dart';
import 'product_image.dart';
import 'rating_stars.dart';

// Ouvre la fiche d'un produit (heroTag relie les deux images)
void openProduct(BuildContext context, Product product, String heroTag) {
  store.addRecent(product.id);
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ProductDetailScreen(product: product, heroTag: heroTag),
    ),
  );
}

// Grille commune à la boutique et aux favoris
const productGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 220,
  mainAxisExtent: 310,
  crossAxisSpacing: AppSpacing.m,
  mainAxisSpacing: AppSpacing.l,
);

// Carte produit
class ProductTile extends StatelessWidget {
  final Product product;

  final String heroPrefix; // évite deux Hero avec le même tag

  const ProductTile({
    super.key,
    required this.product,
    required this.heroPrefix,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final heroTag = '$heroPrefix-${product.id}';

    // chaque produit est un timbre : image encadrée, ville en petites capitales
    return Stamp(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => openProduct(context, product, heroTag),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: heroTag,
                        child: ProductImage(product: product),
                      ),
                      PositionedDirectional(
                        top: AppSpacing.s,
                        start: AppSpacing.s,
                        child: ProductBadges(product: product),
                      ),
                      PositionedDirectional(
                        top: 0,
                        end: 0,
                        child: FavoriteButton(productId: product.id),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s,
                  AppSpacing.xs,
                  AppSpacing.s,
                  AppSpacing.s,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: PosteLabel(product.origin, size: 9.5)),
                        ListenableBuilder(
                          listenable: store,
                          builder: (context, _) {
                            final note = store.ratingOf(product);
                            return note == null
                                ? const SizedBox()
                                : RatingStars(rating: note, compact: true);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    PriceText(product: product),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
