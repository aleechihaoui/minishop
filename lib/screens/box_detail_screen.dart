import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/boxes_data.dart';
import '../data/products_data.dart';
import '../models/gift_box.dart';
import '../models/product.dart';
import '../store.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../utils/catalog_utils.dart';
import '../widgets/cart_button.dart';
import '../widgets/greeting_card.dart';
import '../widgets/product_image.dart';
import '../widgets/staggered_item.dart';
import '../widgets/zellige_painter.dart';

// Personnalisation d'une box
class BoxDetailScreen extends StatefulWidget {
  final BoxTemplate box;

  const BoxDetailScreen({super.key, required this.box});

  @override
  State<BoxDetailScreen> createState() => _BoxDetailScreenState();
}

class _BoxDetailScreenState extends State<BoxDetailScreen> {
  late List<int> ids = [...widget.box.productIds]; // copie modifiable
  Packaging packaging = Packaging.couffin;
  final message = TextEditingController();

  @override
  void dispose() {
    message.dispose();
    super.dispose();
  }

  List<Product> get items => [for (final id in ids) findProduct(products, id)!];

  double get price => boxPrice([for (final p in items) p.price], packaging);

  void _reset() => setState(() {
    ids = [...widget.box.productIds];
    packaging = Packaging.couffin;
    message.clear();
  });

  // Feuille en bas de l'écran pour choisir un produit
  Future<Product?> _choose(String title, List<Product> choices) {
    return showModalBottomSheet<Product>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          if (choices.isEmpty)
            const ListTile(title: Text('Aucun autre article disponible')),
          for (final p in choices)
            ListTile(
              leading: _thumb(p),
              title: Text(p.title),
              subtitle: Text(p.formattedPrice),
              onTap: () => Navigator.pop(context, p),
            ),
        ],
      ),
    );
  }

  // Produits disponibles et pas déjà dans la box
  List<Product> get _available =>
      products.where((p) => store.canAdd(p) && !ids.contains(p.id)).toList();

  Future<void> _replace(int index) async {
    final ancien = items[index];
    final choix = await _choose(
      'Remplacer par…',
      byCategory(_available, ancien.category),
    );
    if (choix != null && mounted) setState(() => ids[index] = choix.id);
  }

  Future<void> _add() async {
    final choix = await _choose('Ajouter un article', _available);
    if (choix != null && mounted) setState(() => ids.add(choix.id));
  }

  void _addToCart() {
    final ok = store.addBox(
      CartBox(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        name: widget.box.name,
        productIds: [...ids],
        packaging: packaging,
        message: message.text.trim(),
      ),
    );
    if (ok) HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? '${widget.box.name} ajoutée au panier'
              : 'Un article de la box n\'est plus en stock',
        ),
      ),
    );
  }

  Widget _thumb(Product p) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.s),
    child: SizedBox.square(dimension: 52, child: ProductImage(product: p)),
  );

  Widget _header() {
    return Hero(
      tag: 'box-${widget.box.id}',
      child: Material(
        borderRadius: BorderRadius.circular(AppRadius.l),
        clipBehavior: Clip.antiAlias,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: AppColors.boxes[widget.box.id]!),
          ),
          child: ZelligeBackground(
            color: AppColors.blanc,
            child: SizedBox(
              height: 130,
              width: double.infinity,
              // l'icône "surgit" à l'ouverture
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.2, end: 1),
                duration: const Duration(milliseconds: 800),
                curve: Curves.elasticOut,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Icon(widget.box.icon, size: 68, color: AppColors.blanc),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final liste = items;
    Widget titre(String t) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.s),
      child: Text(t, style: theme.textTheme.titleLarge),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.box.name),
        actions: const [CartButton()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            Row(
              children: [
                Expanded(child: titre('Contenu (${ids.length}/$maxBoxItems)')),
                TextButton(
                  onPressed: _reset,
                  child: const Text('Réinitialiser'),
                ),
              ],
            ),
            for (var i = 0; i < liste.length; i++)
              StaggeredItem(
                key: ValueKey(liste[i].id),
                index: i,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s),
                    child: Row(
                      children: [
                        _thumb(liste[i]),
                        const SizedBox(width: AppSpacing.m),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                liste[i].title,
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(liste[i].formattedPrice),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remplacer',
                          icon: const Icon(Icons.swap_horiz),
                          onPressed: () => _replace(i),
                        ),
                        IconButton(
                          tooltip: 'Retirer',
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: ids.length > minBoxItems
                              ? () => setState(() => ids.removeAt(i))
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (ids.length < maxBoxItems)
              TextButton.icon(
                onPressed: _add,
                icon: const Icon(Icons.add),
                label: const Text('Ajouter un article'),
              ),
            titre('Emballage'),
            Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              children: [
                for (final e in Packaging.values)
                  ChoiceChip(
                    label: Text('${e.label} · ${formatPrice(e.price)}'),
                    selected: packaging == e,
                    onSelected: (_) => setState(() => packaging = e),
                  ),
              ],
            ),
            titre('Votre carte'),
            TextField(
              controller: message,
              maxLength: 120,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Aïd mabrouk, avec tout mon amour…',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.m),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            // l'aperçu se met à jour pendant la frappe
            ValueListenableBuilder(
              valueListenable: message,
              builder: (context, value, _) => GreetingCard(message: value.text),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: FilledButton(
            onPressed: _addToCart,
            // le prix "compte" jusqu'à sa nouvelle valeur
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: price),
              duration: AppDurations.normale,
              builder: (context, value, _) =>
                  Text('Ajouter la box · ${formatPrice(value)}'),
            ),
          ),
        ),
      ),
    );
  }
}
