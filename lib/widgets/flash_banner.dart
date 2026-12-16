import 'dart:async';

import 'package:flutter/material.dart';

import '../data/products_data.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../utils/catalog_utils.dart';
import '../utils/flash_sale.dart';
import 'price_text.dart';
import 'product_image.dart';
import 'product_tile.dart';
import 'zellige_painter.dart';

// Bandeau "Vente flash" avec compte à rebours jusqu'à minuit
class FlashBanner extends StatefulWidget {
  const FlashBanner({super.key});

  @override
  State<FlashBanner> createState() => _FlashBannerState();
}

class _FlashBannerState extends State<FlashBanner> {
  late final Timer timer;

  @override
  void initState() {
    super.initState();
    // toutes les secondes ; au passage de minuit les produits changent
    timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  // Une case du compte à rebours, le chiffre glisse quand il change
  Widget _box(int value) {
    final texte = '$value'.padLeft(2, '0');
    return Container(
      width: 34,
      margin: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.nuit,
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: AnimatedSwitcher(
        duration: AppDurations.rapide,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Text(
          texte,
          key: ValueKey(texte),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.or,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final reste = untilMidnight(now);
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.l,
        AppSpacing.l,
        0,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.l),
        gradient: const LinearGradient(
          colors: [AppColors.terracotta, AppColors.or],
        ),
      ),
      child: ZelligeBackground(
        color: AppColors.blanc,
        opacity: 0.2,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '⚡ Vente flash',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.blanc,
                      ),
                    ),
                  ),
                  _box(reste.inHours),
                  _box(reste.inMinutes % 60),
                  _box(reste.inSeconds % 60),
                ],
              ),
              const SizedBox(height: AppSpacing.m),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final id in flashIds(now))
                    Expanded(child: _item(context, id)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int id) {
    final p = findProduct(products, id)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.m),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openProduct(context, p, 'flash-$id'),
          child: Column(
            children: [
              SizedBox(
                height: 72,
                child: Hero(
                  tag: 'flash-$id',
                  child: ProductImage(product: p),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Column(
                  children: [
                    Text(
                      p.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    PriceText(product: p),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
