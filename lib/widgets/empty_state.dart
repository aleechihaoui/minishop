import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import 'postal.dart';
import 'zellige_painter.dart';

// Écran vide illustré : zellige + icône + phrase + bouton
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.buttonLabel,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = buttonLabel;

    return ZelligeBackground(
      opacity: 0.08,
      child: Center(
        // défilable pour les petits écrans
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.rotate(
                angle: -0.05,
                child: SizedBox(
                  width: 112,
                  height: 132,
                  child: Stamp(
                    child: Center(
                      child: Icon(
                        icon,
                        size: 44,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.l),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.s),
              Text(message, textAlign: TextAlign.center),
              if (label != null) ...[
                const SizedBox(height: AppSpacing.xl),
                FilledButton(onPressed: onPressed, child: Text(label)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
