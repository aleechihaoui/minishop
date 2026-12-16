import 'package:flutter/material.dart';

import '../data/products_data.dart';
import '../store.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';
import '../utils/catalog_utils.dart';
import '../widgets/cart_button.dart';
import '../widgets/category_chip.dart';
import '../widgets/wheel_card.dart';
import '../widgets/flash_banner.dart';
import '../widgets/featured_card.dart';
import '../widgets/featured_carousel.dart';
import '../widgets/hero_header.dart';
import '../widgets/product_image.dart';
import '../widgets/postal.dart';
import '../widgets/zellige_painter.dart';
import 'regions_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool active; // l'onglet Accueil est-il affiché ?

  const HomeScreen({super.key, required this.active});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final scroll = ScrollController();

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Widget _title(String titre, {String? label, String? arabic}) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.l,
      AppSpacing.xl,
      AppSpacing.l,
      AppSpacing.m,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) PosteLabel(label, arabic: arabic),
        Text(titre, style: Theme.of(context).textTheme.headlineSmall),
      ],
    ),
  );

  // Un rond par catégorie, qui ouvre la boutique filtrée
  Widget _categoryCircles() {
    return SizedBox(
      height: 108,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
        children: [
          for (final (i, c) in categories(products).indexed)
            InkWell(
              borderRadius: BorderRadius.circular(AppRadius.m),
              onTap: () => store.openShop(c),
              child: SizedBox(
                width: 82,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Transform.rotate(
                      angle: i.isEven ? -0.07 : 0.06,
                      child: Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.papier,
                            width: 3.5,
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: AppColors.categorie(c),
                          ),
                          boxShadow: AppShadows.soft(context),
                        ),
                        child: Icon(iconForCategory(c), color: AppColors.blanc),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      categoryLabel(c),
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Bannière qui ouvre la carte des régions, en forme de timbre
  Widget _regionsBanner() {
    final theme = Theme.of(context);
    final sombre = theme.brightness == Brightness.dark;
    final encre = sombre ? AppColors.chaux : AppColors.encre;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.l,
        AppSpacing.l,
        0,
      ),
      child: Stamp(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RegionsScreen()),
            ),
            child: ZelligeBackground(
              color: sombre ? AppColors.or : AppColors.bleu,
              opacity: 0.10,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const PosteLabel('Air mail', arabic: 'بريد جوي'),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Le souk par région',
                            style: AppTypography.affiche(
                              size: 26,
                              color: encre,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Nabeul, Kairouan, Djerba, Tozeur…',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Postmark(
                      top: 'Poste',
                      bottom: 'Régions',
                      size: 68,
                      color: AppColors.rouge.withValues(alpha: 0.75),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Seule cette partie est reconstruite quand l'historique change
  Widget _recentSection() {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (store.recent.isEmpty) return const SizedBox();
        final vus = [
          for (final id in store.recent) products.firstWhere((p) => p.id == id),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title('Vus récemment', label: 'Ton carnet de voyage'),
            SizedBox(
              height: 230,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                itemCount: vus.length,
                separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.l),
                itemBuilder: (_, i) => SizedBox(
                  width: 140,
                  child: FeaturedCard(product: vus[i], heroPrefix: 'recent'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final coupsDeCoeur = sortProducts(
      products,
      SortMode.mieuxNotes,
    ).take(6).toList();

    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: scroll,
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + 88,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeroHeader(
                  active: widget.active,
                  scroll: scroll,
                  onDiscover: store.openShop,
                ),
                const SizedBox(height: AppSpacing.m),
                _categoryCircles(),
                const FlashBanner(),
                const WheelCard(),
                _regionsBanner(),
                _title(
                  'Coups de cœur',
                  label: 'Sélection du marchand',
                  arabic: 'المختارات',
                ),
                FeaturedCarousel(products: coupsDeCoeur),
                _recentSection(),
              ],
            ),
          ),
          // bouton panier posé sur la vidéo
          PositionedDirectional(
            top: MediaQuery.paddingOf(context).top + AppSpacing.s,
            end: AppSpacing.m,
            child: const CircleAvatar(radius: 24, child: CartButton()),
          ),
        ],
      ),
    );
  }
}
