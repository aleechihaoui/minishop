import 'package:flutter/material.dart';

import '../data/products_data.dart';
import '../store.dart';
import '../theme/app_dimens.dart';
import '../widgets/cart_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_tile.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes favoris'),
        actions: const [CartButton()],
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final favoris = products
              .where((p) => store.isFavorite(p.id))
              .toList();

          if (favoris.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border,
              title: 'Pas encore de coup de cœur',
              message: 'Touchez le cœur d\'un produit pour le garder ici.',
              buttonLabel: 'Visiter la boutique',
              onPressed: store.openShop,
            );
          }
          return GridView.builder(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.l,
              AppSpacing.s,
              AppSpacing.l,
              MediaQuery.paddingOf(context).bottom + 88, // bouton du chat
            ),
            gridDelegate: productGridDelegate,
            itemCount: favoris.length,
            itemBuilder: (_, i) =>
                ProductTile(product: favoris[i], heroPrefix: 'fav'),
          );
        },
      ),
    );
  }
}
