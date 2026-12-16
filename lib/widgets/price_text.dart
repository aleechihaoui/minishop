import 'package:flutter/material.dart';

import '../models/product.dart';
import '../store.dart';
import '../theme/app_dimens.dart';
import '../utils/flash_sale.dart';

// Prix actuel, suivi de l'ancien prix barré en cas de promo ou de flash
class PriceText extends StatelessWidget {
  final Product product;
  final bool large;

  const PriceText({super.key, required this.product, this.large = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Poppins aussi pour les grands prix (chiffres plus lisibles)
    final style = large
        ? theme.textTheme.titleMedium?.copyWith(fontSize: 22)
        : theme.textTheme.titleSmall;

    // reconstruit à minuit, quand les ventes flash changent
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final prix = priceNow(product);
        final ancien = prix < product.price ? product.price : product.oldPrice;
        final promo = ancien != null && ancien > prix;

        // FittedBox réduit le texte si la carte est trop étroite
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            children: [
              Text(
                formatPrice(prix),
                style: style?.copyWith(
                  color: promo
                      ? theme.colorScheme.secondary
                      : theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (promo) ...[
                const SizedBox(width: AppSpacing.s),
                Text(
                  formatPrice(ancien),
                  style: theme.textTheme.bodySmall?.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
