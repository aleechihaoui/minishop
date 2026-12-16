import 'package:flutter/material.dart';

import '../models/gift_box.dart';
import '../models/product.dart';
import '../store.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../utils/flash_sale.dart';
import '../widgets/empty_state.dart';
import '../widgets/free_shipping_bar.dart';
import '../widgets/product_image.dart';
import '../widgets/totals_summary.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final promoField = TextEditingController();
  String? promoError;

  @override
  void dispose() {
    promoField.dispose();
    super.dispose();
  }

  // Ferme le panier et affiche la boutique
  void _goToShop() {
    Navigator.popUntil(context, (route) => route.isFirst);
    store.openShop();
  }

  void _applyPromo() {
    final ok = store.applyPromo(promoField.text);
    if (ok) {
      promoField.clear();
      FocusScope.of(context).unfocus();
    }
    setState(() => promoError = ok ? null : 'Code inconnu');
  }

  // Suppression avec possibilité d'annuler
  void _delete(Product p) {
    final quantite = store.quantity(p.id);
    store.removeFromCart(p.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${p.title} retiré du panier'),
          persist: false, // disparaît seule malgré le bouton
          action: SnackBarAction(
            label: 'Annuler',
            onPressed: () => store.setQuantity(p.id, quantite),
          ),
        ),
      );
  }

  // Une box : un seul article, avec son contenu
  Widget _boxLine(CartBox box) {
    final theme = Theme.of(context);
    final contenu = store.productsOf(box).map((p) => p.title).join(', ');

    return Dismissible(
      key: ValueKey(box.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        store.removeBox(box);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('${box.name} retirée du panier'),
              persist: false,
              action: SnackBarAction(
                label: 'Annuler',
                onPressed: () => store.addBox(box),
              ),
            ),
          );
      },
      background: const Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: Icon(Icons.delete_outline, color: AppColors.terracotta),
        ),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.m),
        child: ListTile(
          leading: Icon(
            Icons.card_giftcard,
            color: theme.colorScheme.secondary,
          ),
          title: Text('${box.name} · ${formatPrice(store.priceOfBox(box))}'),
          subtitle: Text(
            '$contenu\n${box.packaging.label}'
            '${box.message.isEmpty ? '' : '\nCarte : ${box.message}'}',
          ),
        ),
      ),
    );
  }

  Widget _line(Product p) {
    final theme = Theme.of(context);
    final q = store.quantity(p.id);

    // glisser vers la gauche pour supprimer
    return Dismissible(
      key: ValueKey(p.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _delete(p),
      background: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.m),
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.terracotta,
          borderRadius: BorderRadius.circular(AppRadius.m),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.blanc),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.m),
        padding: const EdgeInsets.all(AppSpacing.s),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.m),
          boxShadow: AppShadows.soft(context),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.s),
              child: SizedBox.square(
                dimension: 68,
                child: ProductImage(product: p),
              ),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    formatPrice(priceNow(p) * q),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Moins',
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: q > 1
                            ? () => store.setQuantity(p.id, q - 1)
                            : null,
                      ),
                      Text('$q', style: theme.textTheme.titleMedium),
                      IconButton(
                        tooltip: 'Plus',
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: store.canAdd(p)
                            ? () => store.setQuantity(p.id, q + 1)
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _promoSection() {
    final code = store.promo;
    if (code != null) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: InputChip(
          avatar: const Icon(Icons.local_offer_outlined),
          label: Text('Code $code appliqué'),
          onDeleted: store.removePromo,
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            controller: promoField,
            textCapitalization: TextCapitalization.characters,
            onSubmitted: (_) => _applyPromo(),
            decoration: InputDecoration(
              hintText: 'Code promo',
              errorText: promoError,
              prefixIcon: const Icon(Icons.local_offer_outlined),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        FilledButton(onPressed: _applyPromo, child: const Text('OK')),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final vide = store.cartIsEmpty;

        return Scaffold(
          appBar: AppBar(title: const Text('Mon panier')),
          body: vide
              ? EmptyState(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Votre couffin est vide',
                  message: 'Le souk vous attend : harissa, poteries, jasmin…',
                  buttonLabel: 'Visiter la boutique',
                  onPressed: _goToShop,
                )
              : ListView(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  children: [
                    FreeShippingBar(totals: store.totals),
                    const SizedBox(height: AppSpacing.l),
                    for (final p in store.cartProducts) _line(p),
                    for (final b in store.boxes) _boxLine(b),
                    const SizedBox(height: AppSpacing.s),
                    _promoSection(),
                    const SizedBox(height: AppSpacing.l),
                    TotalsSummary(totals: store.totals),
                  ],
                ),
          bottomNavigationBar: vide
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.l),
                    child: FilledButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CheckoutScreen(),
                        ),
                      ),
                      child: const Text('Commander'),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
