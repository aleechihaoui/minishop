import 'package:flutter/material.dart';

import '../data/products_data.dart';
import '../models/product.dart';
import '../store.dart';
import '../theme/app_dimens.dart';
import '../utils/catalog_utils.dart';
import '../widgets/brand_header.dart';
import 'orders_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sombre = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.l,
        ),
        children: [
          const BrandHeader(subtitle: 'Marhba bik ! Bienvenue chez vous.'),
          const SizedBox(height: AppSpacing.l),
          // seul ce nombre dépend des commandes
          ListenableBuilder(
            listenable: store,
            builder: (context, _) => ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: const Text('Mes commandes'),
              subtitle: Text('${store.orders.length} commande(s)'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrdersScreen()),
              ),
            ),
          ),

          ListenableBuilder(
              listenable: store,
              builder: (context, _) => LoyaltyCard(),
            ),


          SwitchListTile(
            secondary: Icon(sombre ? Icons.dark_mode : Icons.light_mode),
            title: const Text('Nuit du souk'),
            subtitle: const Text('Thème sombre'),
            value: sombre,
            onChanged: (_) => store.toggleTheme(),
          ),
          ListTile(
            leading: const Icon(Icons.storefront),
            title: Text('${products.length} produits d\'artisans'),
            subtitle: Text(
              'Prix moyen : ${formatPrice(averagePrice(products))}',
            ),
          ),
        ],
      ),
    );
  }
  
}
class LoyaltyCard extends StatelessWidget {
  const LoyaltyCard({super.key});

  @override
  Widget build(BuildContext context) {
    // on additionne le total de toutes les commandes
    double depense = 0;
    for (final o in store.orders) {
      depense += o.total;
    }
    final points = depense.toInt();

    String niveau = 'Bronze';
    if (points >= 500) {
      niveau = 'Or';
    } else if (points >= 200) {
      niveau = 'Argent';
    }

    return Card(
      margin: const EdgeInsets.all(AppSpacing.l),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          children: [
            Text('Carte du souk : $niveau'),
            const SizedBox(height: AppSpacing.s),
            Text('$points points'),
            const SizedBox(height: AppSpacing.s),
            // la barre est pleine à 500 points
            LinearProgressIndicator(value: (points / 500).clamp(0.0, 1.0)),
          ],
        ),
      ),
    );
  }
}