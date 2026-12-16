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
