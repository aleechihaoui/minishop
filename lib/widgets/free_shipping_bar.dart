import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/app_dimens.dart';
import '../utils/cart_utils.dart';

// "Encore X DT pour la livraison gratuite", avec une barre animée
class FreeShippingBar extends StatelessWidget {
  final CartTotals totals;

  const FreeShippingBar({super.key, required this.totals});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final gratuite = totals.shipping == 0;
    final reste = freeShippingThreshold - totals.subtotal;
    final part = gratuite ? 1.0 : totals.subtotal / freeShippingThreshold;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              gratuite ? Icons.check_circle : Icons.local_shipping_outlined,
              color: gratuite ? colors.tertiary : colors.secondary,
            ),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Text(
                gratuite
                    ? 'Livraison gratuite, mabrouk !'
                    : 'Encore ${formatPrice(reste)} '
                          'pour la livraison gratuite',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s),
        // la barre glisse de l'ancienne valeur vers la nouvelle
        TweenAnimationBuilder<double>(
          tween: Tween(end: part.clamp(0.0, 1.0)),
          duration: AppDurations.normale,
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => LinearProgressIndicator(
            value: value,
            minHeight: 8,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            color: gratuite ? colors.tertiary : colors.secondary,
          ),
        ),
      ],
    );
  }
}
