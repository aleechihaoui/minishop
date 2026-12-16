import 'package:flutter/material.dart';

import '../screens/wheel_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

// Raccourci vers la roue de la chance
class WheelCard extends StatelessWidget {
  const WheelCard({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.l,
        AppSpacing.l,
        0,
      ),
      child: Material(
        color: AppColors.olive,
        borderRadius: BorderRadius.circular(AppRadius.l),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: const Icon(
            Icons.casino_outlined,
            color: AppColors.blanc,
            size: 34,
          ),
          title: Text(
            'Roue de la chance',
            style: textTheme.titleMedium?.copyWith(color: AppColors.blanc),
          ),
          subtitle: Text(
            'Un tour par jour',
            style: textTheme.bodySmall?.copyWith(color: AppColors.blanc),
          ),
          trailing: const Icon(Icons.chevron_right, color: AppColors.blanc),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const WheelScreen()),
          ),
        ),
      ),
    );
  }
}
