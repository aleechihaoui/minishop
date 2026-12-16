import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

class RatingStars extends StatelessWidget {
  final double? rating;
  final bool compact; // true : une seule étoile + la note
  const RatingStars({super.key, required this.rating, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    final r = rating;
    if (r == null) {
      return Text('Pas encore noté', style: style);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (compact)
          const Icon(Icons.star_rounded, size: 16, color: AppColors.or)
        else
          for (var i = 1; i <= 5; i++)
            Icon(
              i <= r.round() ? Icons.star_rounded : Icons.star_border_rounded,
              size: 18,
              color: AppColors.or,
            ),
        const SizedBox(width: AppSpacing.xs),
        Text(r.toStringAsFixed(1), style: style),
      ],
    );
  }
}
