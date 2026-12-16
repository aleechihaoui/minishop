import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import 'postal.dart';
import 'zellige_painter.dart';

const _videoPath = 'assets/videos/hero.mp4';

// En-tête de l'accueil : vidéo en boucle, ou fond animé si elle n'existe pas
class HeroHeader extends StatefulWidget {
  final bool active; // false quand on quitte l'onglet Accueil
  final ScrollController scroll; // pour l'effet parallaxe
  final VoidCallback onDiscover;

  const HeroHeader({
    super.key,
    required this.active,
    required this.scroll,
    required this.onDiscover,
  });

  @override
  State<HeroHeader> createState() => _HeroHeaderState();
}

class _HeroHeaderState extends State<HeroHeader>
    with SingleTickerProviderStateMixin {
  VideoPlayerController? video; // reste null sans vidéo
  late final fond = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  @override
  void initState() {
    super.initState();
    _chargerVideo();
  }

  Future<void> _chargerVideo() async {
    // on vérifie d'abord que le fichier est bien dans les assets
    final assets = await AssetManifest.loadFromAssetBundle(rootBundle);
    if (!assets.listAssets().contains(_videoPath)) return;

     final controller = VideoPlayerController.asset(_videoPath);
    try {
      await controller.initialize();
      await controller.setVolume(0); // muette
      await controller.setLooping(true);
    } catch (e) {
      // plateforme sans vidéo : on garde le fond animé
      debugPrint('Erreur vidéo : $e');
      await controller.dispose();
      return;
    }
    if (!mounted) {
      await controller.dispose();
      return;
    }
    setState(() => video = controller);
    _lectureOuPause();
  }

  // Lecture seulement si l'accueil est réellement visible
  void _lectureOuPause() {
    final visible =
        widget.active && (ModalRoute.of(context)?.isCurrent ?? true);
    final animationsOk = !MediaQuery.disableAnimationsOf(context);

    visible ? video?.play() : video?.pause();

    if (video == null && visible && animationsOk) {
      if (!fond.isAnimating) fond.repeat(reverse: true);
    } else {
      fond.stop();
    }
  }

  // appelé quand une page s'ouvre ou se ferme par-dessus l'accueil
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lectureOuPause();
  }

  @override
  void didUpdateWidget(HeroHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    _lectureOuPause();
  }

  @override
  void dispose() {
    video?.dispose();
    fond.dispose();
    super.dispose();
  }

  Widget _background() {
    final v = video;
    if (v != null) {
      // la vidéo remplit tout l'en-tête, quitte à être rognée
      return FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: v.value.size.width,
          height: v.value.size.height,
          child: VideoPlayer(v),
        ),
      );
    }
    return AnimatedBuilder(
      animation: fond,
      builder: (context, _) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-1 + fond.value * 2, -1),
            end: Alignment(1 - fond.value * 2, 1),
            colors: const [
              AppColors.bleu,
              AppColors.nuit,
              AppColors.terracotta,
            ],
          ),
        ),
        // le motif glisse lentement
        child: ClipRect(
          child: OverflowBox(
            maxWidth: double.infinity,
            maxHeight: double.infinity,
            child: Transform.translate(
              offset: Offset(fond.value * 56, fond.value * 28),
              child: CustomPaint(
                size: const Size(900, 700),
                painter: ZelligePainter(
                  color: AppColors.or.withValues(alpha: 0.28),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hauteur = max(340.0, MediaQuery.sizeOf(context).height * 0.52);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(AppRadius.l),
      ),
      child: SizedBox(
        height: hauteur,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // parallaxe : le fond défile moins vite que la page
            AnimatedBuilder(
              animation: widget.scroll,
              child: _background(),
              builder: (context, child) {
                final defilement = widget.scroll.hasClients
                    ? max(0.0, widget.scroll.offset)
                    : 0.0;
                return Transform.translate(
                  offset: Offset(0, defilement * 0.45),
                  child: child,
                );
              },
            ),
            // dégradé sombre pour lire le texte
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AppColors.nuit],
                ),
              ),
            ),
            // coup de tampon de la poste, en haut à gauche
            PositionedDirectional(
              top: MediaQuery.paddingOf(context).top + AppSpacing.l,
              start: AppSpacing.l,
              child: Postmark(
                top: 'MiniSouk',
                bottom: 'Tunisie',
                size: 84,
                waves: true,
                color: AppColors.chaux.withValues(alpha: 0.75),
              ),
            ),
            PositionedDirectional(
              start: AppSpacing.xl,
              end: AppSpacing.xl,
              bottom: AppSpacing.xl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PosteLabel(
                    'Air mail · Tunisie',
                    arabic: 'بريد جوي',
                    color: AppColors.or,
                  ),
                  const SizedBox(height: AppSpacing.s),
                  Text(
                    'Le souk tunisien dans ta poche',
                    style: textTheme.headlineMedium?.copyWith(
                      color: AppColors.chaux,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  DoubleRule(color: AppColors.or.withValues(alpha: 0.8)),
                  const SizedBox(height: AppSpacing.l),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.or,
                      foregroundColor: AppColors.encre,
                    ),
                    onPressed: widget.onDiscover,
                    child: const Text('Découvrir'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
