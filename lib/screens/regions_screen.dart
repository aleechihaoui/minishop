import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/products_data.dart';
import '../data/regions.dart';
import '../models/product.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';
import '../widgets/postal.dart';
import '../widgets/product_tile.dart';
import '../widgets/zellige_painter.dart';

// Carte stylisée de la Tunisie : un point par ville, qui ouvre ses produits
class RegionsScreen extends StatefulWidget {
  const RegionsScreen({super.key});

  @override
  State<RegionsScreen> createState() => _RegionsScreenState();
}

class _RegionsScreenState extends State<RegionsScreen>
    with SingleTickerProviderStateMixin {
  String? selected; // ville dont le panneau est ouvert

  late final pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // l'onde est coupée si l'utilisateur a désactivé les animations
    if (MediaQuery.disableAnimationsOf(context)) {
      pulse.stop();
    } else if (!pulse.isAnimating) {
      pulse.repeat();
    }
  }

  // Produits regroupés par ville (seules les villes avec des produits)
  late final Map<String, List<Product>> byCity = {
    for (final r in regions)
      if (products.any((p) => p.origin == r.name))
        r.name: products.where((p) => p.origin == r.name).toList(),
  };

  List<Region> get visibleRegions =>
      regions.where((r) => byCity.containsKey(r.name)).toList();

  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  Future<void> _openCity(Region region) async {
    HapticFeedback.selectionClick();
    setState(() => selected = region.name);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CitySheet(region: region, items: byCity[region.name]!),
    );
    if (mounted) setState(() => selected = null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final villes = visibleRegions;

    return Scaffold(
      appBar: AppBar(title: const Text('Le souk par région')),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.l,
                0,
                AppSpacing.l,
                AppSpacing.s,
              ),
              child: Text(
                'Touche une ville pour découvrir ce que ses artisans fabriquent.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            Expanded(
              // la carte entière est un grand timbre ; la mer est teintée
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                child: Stamp(
                  padding: 9,
                  child: ColoredBox(
                    // la Méditerranée, bleu délavé comme sur une vieille carte
                    color: theme.brightness == Brightness.dark
                        ? AppColors.bleu.withValues(alpha: 0.18)
                        : const Color(0xFFC6D9E3),
                    child: Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.m),
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: _Projection.aspect,
                              child: LayoutBuilder(
                                builder: (context, box) => _MapLayer(
                                  size: box.biggest,
                                  regions: villes,
                                  counts: {
                                    for (final e in byCity.entries)
                                      e.key: e.value.length,
                                  },
                                  selected: selected,
                                  pulse: pulse,
                                  onTap: _openCity,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const PositionedDirectional(
                          top: AppSpacing.s,
                          start: AppSpacing.s,
                          child: PosteLabel(
                            'Rép. tunisienne',
                            arabic: 'الجمهورية التونسية',
                            size: 9,
                          ),
                        ),
                        PositionedDirectional(
                          bottom: AppSpacing.m,
                          end: AppSpacing.m,
                          child: Postmark(
                            top: 'Poste',
                            bottom: 'Tunisie',
                            size: 70,
                            color: AppColors.rouge.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // les mêmes villes en liste, pratique quand les points sont petits
            SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.l,
                  vertical: AppSpacing.m,
                ),
                itemCount: villes.length,
                separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s),
                itemBuilder: (_, i) {
                  final r = villes[i];
                  return ActionChip(
                    avatar: const Icon(Icons.place_outlined, size: 18),
                    label: Text('${r.name} · ${byCity[r.name]!.length}'),
                    onPressed: () => _openCity(r),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Convertit (longitude, latitude) en position à l'écran
class _Projection {
  static const minLon = 7.0, maxLon = 12.3;
  static const minLat = 30.0, maxLat = 37.5;
  static const kx = 0.83; // cos(34°) : évite une carte écrasée

  static double get aspect => (maxLon - minLon) * kx / (maxLat - minLat);

  final Size size;
  const _Projection(this.size);

  Offset call(double lon, double lat) => Offset(
    (lon - minLon) / (maxLon - minLon) * size.width,
    (maxLat - lat) / (maxLat - minLat) * size.height,
  );

  Path path(List<(double, double)> points) {
    final p = Path();
    for (final (i, (lon, lat)) in points.indexed) {
      final o = call(lon, lat);
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    return p..close();
  }
}

class _MapLayer extends StatelessWidget {
  final Size size;
  final List<Region> regions;
  final Map<String, int> counts;
  final String? selected;
  final Animation<double> pulse;
  final ValueChanged<Region> onTap;

  const _MapLayer({
    required this.size,
    required this.regions,
    required this.counts,
    required this.selected,
    required this.pulse,
    required this.onTap,
  });

  static const hit = 36.0; // zone tactile autour de chaque point

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sombre = theme.brightness == Brightness.dark;
    final proj = _Projection(size);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _TunisiaPainter(
              proj: proj,
              land: sombre ? const Color(0xFF3A3026) : AppColors.chaux,
              border: sombre ? AppColors.or : AppColors.sepia,
            ),
          ),
        ),
        for (final r in regions) ..._city(context, proj(r.lon, r.lat), r),
      ],
    );
  }

  List<Widget> _city(BuildContext context, Offset o, Region r) {
    final n = counts[r.name] ?? 0;
    final actif = r.name == selected;
    final rayon = math.min(6.0 + n * 2, 12.0); // plus de produits = plus gros
    final theme = Theme.of(context);
    // halo couleur terre : le nom reste lisible même sur le trait de côte
    final halo = theme.colorScheme.surfaceContainer;
    final style = theme.textTheme.labelSmall?.copyWith(
      fontWeight: actif ? FontWeight.w700 : FontWeight.w600,
      shadows: [
        for (final d in const [
          Offset(1, 1),
          Offset(-1, -1),
          Offset(1, -1),
          Offset(-1, 1),
        ])
          Shadow(color: halo, offset: d, blurRadius: 2),
      ],
    );

    return [
      Positioned(
        left: o.dx - hit / 2,
        top: o.dy - hit / 2,
        width: hit,
        height: hit,
        child: Semantics(
          button: true,
          label: '${r.name}, $n produits',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTap(r),
            child: _Dot(radius: rayon, active: actif, pulse: pulse),
          ),
        ),
      ),
      Positioned(
        top: o.dy - 8,
        left: r.labelLeft ? null : o.dx + rayon + 3,
        right: r.labelLeft ? size.width - o.dx + rayon + 3 : null,
        child: GestureDetector(
          onTap: () => onTap(r),
          child: ExcludeSemantics(
            child: Text(r.name, style: style, softWrap: false),
          ),
        ),
      ),
    ];
  }
}

// Un point de ville ; le point sélectionné émet une onde
class _Dot extends StatelessWidget {
  final double radius;
  final bool active;
  final Animation<double> pulse;

  const _Dot({required this.radius, required this.active, required this.pulse});

  @override
  Widget build(BuildContext context) {
    final couleur = active ? AppColors.or : AppColors.rouge;
    final point = AnimatedContainer(
      duration: AppDurations.rapide,
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: couleur,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.papier, width: 2),
        boxShadow: AppShadows.soft(context),
      ),
    );

    if (!active) return Center(child: point);
    return AnimatedBuilder(
      animation: pulse,
      builder: (_, child) => Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Container(
            width: radius * 2 * (1 + pulse.value * 1.4),
            height: radius * 2 * (1 + pulse.value * 1.4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: couleur.withValues(alpha: 0.4 * (1 - pulse.value)),
            ),
          ),
          child!,
        ],
      ),
      child: point,
    );
  }
}

class _TunisiaPainter extends CustomPainter {
  final _Projection proj;
  final Color land;
  final Color border;

  _TunisiaPainter({
    required this.proj,
    required this.land,
    required this.border,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final formes = [proj.path(tunisiaOutline), proj.path(djerbaOutline)];
    final remplissage = Paint()..color = land;
    final contour = Paint()
      ..color = border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;

    for (final f in formes) {
      canvas.drawShadow(f, AppColors.noir, 3, false);
      canvas.drawPath(f, remplissage);
      canvas.drawPath(f, contour);
    }
  }

  @override
  bool shouldRepaint(_TunisiaPainter old) =>
      old.proj.size != proj.size || old.land != land || old.border != border;
}

// Panneau du bas : un timbre au nom de la ville, puis ses produits
class _CitySheet extends StatelessWidget {
  final Region region;
  final List<Product> items;

  const _CitySheet({required this.region, required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sombre = theme.brightness == Brightness.dark;
    final encre = sombre ? AppColors.chaux : AppColors.encre;
    final artisans = {for (final p in items) p.artisan}.join(', ');
    final n = items.length;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.62,
      minChildSize: 0.35,
      maxChildSize: 0.92,
      builder: (context, controller) => CustomScrollView(
        controller: controller,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.l,
              0,
              AppSpacing.l,
              AppSpacing.l,
            ),
            sliver: SliverToBoxAdapter(
              child: Stamp(
                padding: 9,
                child: ZelligeBackground(
                  color: sombre ? AppColors.or : AppColors.bleu,
                  opacity: 0.08,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.l),
                    child: Stack(
                      children: [
                        PositionedDirectional(
                          top: 0,
                          end: 0,
                          child: Postmark(
                            top: region.name,
                            bottom: 'Tunisie',
                            size: 72,
                            color: AppColors.rouge.withValues(alpha: 0.7),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const PosteLabel('Air mail', arabic: 'بريد جوي'),
                            const SizedBox(height: AppSpacing.s),
                            Padding(
                              // laisse la place au cachet
                              padding: const EdgeInsetsDirectional.only(
                                end: 64,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  region.name.toUpperCase(),
                                  style: AppTypography.affiche(
                                    size: 44,
                                    color: encre,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              region.arabic,
                              textDirection: TextDirection.rtl,
                              style: AppTypography.arabe(
                                size: 22,
                                color: AppColors.rouge,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s),
                            DoubleRule(color: encre),
                            const SizedBox(height: AppSpacing.s),
                            Text(
                              '$n produit${n > 1 ? 's' : ''} · $artisans',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.l,
              0,
              AppSpacing.l,
              MediaQuery.paddingOf(context).bottom + AppSpacing.xl,
            ),
            sliver: SliverGrid.builder(
              gridDelegate: productGridDelegate,
              itemCount: items.length,
              itemBuilder: (_, i) =>
                  ProductTile(product: items[i], heroPrefix: 'region'),
            ),
          ),
        ],
      ),
    );
  }
}
