import 'package:flutter/material.dart';

import '../models/order.dart';
import '../models/product.dart';
import '../store.dart';
import '../theme/app_dimens.dart';
import '../widgets/empty_state.dart';
import '../widgets/order_tracker.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  Widget _card(BuildContext context, Order o) {
    final theme = Theme.of(context);
    final d = o.date;
    String deux(int n) => '$n'.padLeft(2, '0');

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.l),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Commande ${o.number}', style: theme.textTheme.titleLarge),
            Text(
              '${deux(d.day)}/${deux(d.month)}/${d.year} à '
              '${deux(d.hour)}:${deux(d.minute)} · ${o.governorate}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.l),
            OrderTracker(key: ValueKey(o.date), date: o.date),
            const Divider(),
            for (final l in o.lines) Text('${l.quantity} × ${l.title}'),
            const SizedBox(height: AppSpacing.s),
            Text(
              'Total : ${formatPrice(o.total)}',
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes commandes')),
      body: store.orders.isEmpty
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Aucune commande',
              message: 'Vos colis du souk apparaîtront ici.',
              buttonLabel: 'Visiter la boutique',
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
                store.openShop();
              },
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.l),
              itemCount: store.orders.length,
              itemBuilder: (context, i) => _card(context, store.orders[i]),
            ),
    );
  }
}
