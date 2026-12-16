import 'package:flutter/material.dart';

import '../data/boxes_data.dart';
import '../data/products_data.dart';
import '../models/gift_box.dart';
import '../models/product.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../utils/catalog_utils.dart';
import '../widgets/cart_button.dart';
import '../widgets/staggered_item.dart';
import '../widgets/zellige_painter.dart';
import 'box_detail_screen.dart';

// Grandes cartes colorées : une par box
class BoxScreen extends StatelessWidget {
  const BoxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Les box du souk'),
        actions: const [CartButton()],
      ),
      body: ListView.builder(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.l,
          AppSpacing.s,
          AppSpacing.l,
          MediaQuery.paddingOf(context).bottom + 88,
        ),
        itemCount: boxTemplates.length,
        itemBuilder: (context, i) => StaggeredItem(
          index: i,
          child: _BoxCard(box: boxTemplates[i]),
        ),
      ),
    );
  }
}

class _BoxCard extends StatelessWidget {
  final BoxTemplate box;

  const _BoxCard({required this.box});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // prix de la composition d'origine, dans l'emballage le moins cher
    final prix = boxPrice([
      for (final id in box.productIds) findProduct(products, id)!.price,
    ], Packaging.kraft);
    final rayon = BorderRadius.circular(AppRadius.l);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.l),
      decoration: BoxDecoration(
        borderRadius: rayon,
        boxShadow: AppShadows.soft(context),
      ),
      child: Hero(
        tag: 'box-${box.id}',
        child: Material(
          borderRadius: rayon,
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: AppColors.boxes[box.id]!),
            ),
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BoxDetailScreen(box: box)),
              ),
              child: ZelligeBackground(
                color: AppColors.blanc,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              box.name,
                              style: textTheme.titleLarge?.copyWith(
                                color: AppColors.blanc,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              box.tagline,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.blanc,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.m),
                            Text(
                              'Dès ${formatPrice(prix)}',
                              style: textTheme.titleMedium?.copyWith(
                                color: AppColors.chaux,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(box.icon, size: 60, color: AppColors.blanc),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
