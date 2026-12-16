import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/app_dimens.dart';
import '../utils/cart_utils.dart';

// Détail du prix : articles, remise, livraison, total
class TotalsSummary extends StatelessWidget {
  final CartTotals totals;

  const TotalsSummary({super.key, required this.totals});

  Widget _row(String label, String value, [TextStyle? style]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final grand = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w700, fontSize: 18);

    return Column(
      children: [
        _row('Sous-total', formatPrice(totals.subtotal)),
        if (totals.discount > 0)
          _row('Remise', '-${formatPrice(totals.discount)}'),
        _row(
          'Livraison',
          totals.shipping == 0 ? 'Offerte' : formatPrice(totals.shipping),
        ),
        const Divider(),
        _row('Total', formatPrice(totals.total), grand),
      ],
    );
  }
}
