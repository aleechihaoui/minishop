import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';
import 'postal.dart';
import 'zellige_painter.dart';

// En-tête façon timbre : papier ancien, nom de la marque, cachet de la poste
// et bord inférieur dentelé
class BrandHeader extends StatelessWidget {
  final String subtitle;
  final Widget? action;

  const BrandHeader({super.key, required this.subtitle, this.action});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sombre = theme.brightness == Brightness.dark;
    final encre = sombre ? AppColors.chaux : AppColors.encre;
    final bouton = action;

    return ClipPath(
      clipper: const PerforatedClipper.bottomOnly(),
      child: ColoredBox(
        color: theme.colorScheme.surfaceContainer,
        child: PaperGrain(
          child: ZelligeBackground(
            color: sombre ? AppColors.or : AppColors.bleu,
            opacity: 0.10,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                MediaQuery.paddingOf(context).top + AppSpacing.l,
                AppSpacing.xl,
                AppSpacing.xl + 6, // place pour la dentelure
              ),
              child: Stack(
                children: [
                  PositionedDirectional(
                    top: 0,
                    end: 0,
                    child: Postmark(
                      top: 'MiniSouk',
                      bottom: 'Tunis',
                      size: 74,
                      color: AppColors.rouge.withValues(alpha: 0.7),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const PosteLabel('Tunisie', arabic: 'تونس'),
                      const SizedBox(height: AppSpacing.s),
                      Text(
                        'سوق تونس',
                        textDirection: TextDirection.rtl,
                        style: AppTypography.arabe(
                          size: 22,
                          color: AppColors.rouge,
                        ),
                      ),
                      Text(
                        'MiniSouk',
                        style: AppTypography.affiche(size: 44, color: encre),
                      ),
                      const SizedBox(height: AppSpacing.m),
                      DoubleRule(color: encre),
                      const SizedBox(height: AppSpacing.s),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: encre.withValues(alpha: 0.85),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      if (bouton != null) ...[
                        const SizedBox(height: AppSpacing.l),
                        bouton,
                      ],
                    ],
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
