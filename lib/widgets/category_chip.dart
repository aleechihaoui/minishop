import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';

// "épices" devient "Épices"
String categoryLabel(String c) => c[0].toUpperCase() + c.substring(1);

// Chip de catégorie avec changement de couleur animé
class CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final texte = selected ? colors.onPrimary : colors.onSurface;
    final rayon = BorderRadius.circular(AppRadius.s);

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.s),
      child: AnimatedContainer(
        duration: AppDurations.rapide,
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.surfaceContainer,
          borderRadius: rayon,
          border: Border.all(
            color: selected ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: rayon,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: texte),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: texte),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
