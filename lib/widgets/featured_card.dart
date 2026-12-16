import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/app_dimens.dart';
import 'arch_clipper.dart';
import 'price_text.dart';
import 'product_image.dart';
import 'product_tile.dart';

// Carte mise en avant : image en arche
class FeaturedCard extends StatelessWidget {
  final Product product;

  final String heroPrefix;

  const FeaturedCard({
    super.key,
    required this.product,
    required this.heroPrefix,
  });

  @override
  Widget build(BuildContext context) {
    final heroTag = '$heroPrefix-${product.id}';

    return SizedBox(
      width: 168,
      child: GestureDetector(
        onTap: () => openProduct(context, product, heroTag),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Hero(
                tag: heroTag,
                child: ClipPath(
                  clipper: const ArchClipper(),
                  child: SizedBox.expand(child: ProductImage(product: product)),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              product.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            PriceText(product: product),
          ],
        ),
      ),
    );
  }
}
