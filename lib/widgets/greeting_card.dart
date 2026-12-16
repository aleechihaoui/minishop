import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';
import 'zellige_painter.dart';

// Aperçu de la carte jointe à la box
class GreetingCard extends StatelessWidget {
  final String message;

  const GreetingCard({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleLarge;

    return ZelligeBackground(
      color: AppColors.terracotta,
      opacity: 0.6,
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.m),
        padding: const EdgeInsets.all(AppSpacing.xl),
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 130),
        decoration: BoxDecoration(
          color: AppColors.chaux,
          border: Border.all(color: AppColors.or, width: 2),
          borderRadius: BorderRadius.circular(AppRadius.s),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message.trim().isEmpty ? 'Votre message ici' : message,
              textAlign: TextAlign.center,
              style: style?.copyWith(color: AppColors.encre, fontSize: 18),
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              'مينيسوق',
              textDirection: TextDirection.rtl,
              style: AppTypography.arabe(size: 16, color: AppColors.terracotta),
            ),
          ],
        ),
      ),
    );
  }
}
