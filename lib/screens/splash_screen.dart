import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/postal.dart';
import '../widgets/zellige_painter.dart';
import 'main_screen.dart';

// Écran de démarrage : le zellige se dessine, puis le logo apparaît
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  late final dessin = CurvedAnimation(
    parent: controller,
    curve: const Interval(0, 0.75, curve: Curves.easeInOut),
  );
  late final logo = CurvedAnimation(
    parent: controller,
    curve: const Interval(0.35, 0.85, curve: Curves.easeOutBack),
  );

  @override
  void initState() {
    super.initState();
    controller.forward().then((_) => _ouvrirAccueil());
  }

  // Transition en fondu vers l'application
  void _ouvrirAccueil() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, _, _) => const MainScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.nuit,
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, child) => CustomPaint(
          painter: ZelligePainter(
            color: AppColors.or.withValues(alpha: 0.30),
            taille: 72,
            progress: dessin.value,
          ),
          child: Center(
            child: Opacity(
              opacity: logo.value.clamp(0, 1),
              child: Transform.scale(
                scale: 0.7 + 0.3 * logo.value,
                child: child,
              ),
            ),
          ),
        ),
        // le logo n'est construit qu'une fois
        child: SizedBox(
          width: 250,
          child: Stamp(
            paper: AppColors.papier,
            padding: 10,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PosteLabel(
                    'Tunisie',
                    arabic: 'تونس',
                    color: AppColors.sepia,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'سوق تونس',
                    textDirection: TextDirection.rtl,
                    style: AppTypography.arabe(
                      size: 24,
                      color: AppColors.rouge,
                    ),
                  ),
                  FittedBox(
                    child: Text(
                      'MiniSouk',
                      style: AppTypography.affiche(
                        size: 44,
                        color: AppColors.encre,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const DoubleRule(color: AppColors.encre),
                  const SizedBox(height: 10),
                  Text(
                    'Artisans & terroirs',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.sepia,
                      fontStyle: FontStyle.italic,
                    ),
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
