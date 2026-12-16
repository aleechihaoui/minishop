import 'dart:async';

import 'package:flutter/material.dart';

import '../data/products_data.dart';
import '../models/product.dart';
import '../store.dart';
import '../theme/app_dimens.dart';
import '../utils/catalog_utils.dart';
import '../utils/flash_sale.dart';
import '../widgets/cart_button.dart';
import '../widgets/category_chip.dart';
import '../widgets/shimmer_grid.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_image.dart';
import '../widgets/product_tile.dart';
import '../widgets/staggered_item.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final search = TextEditingController();
  String? category = store.shopCategory;
  bool loading = true; // squelette affiché au premier chargement
  late final Timer timer;
  SortMode sort = SortMode.defaut;

  static const sortLabels = {
    SortMode.defaut: 'Sélection',
    SortMode.prixCroissant: 'Prix croissant',
    SortMode.prixDecroissant: 'Prix décroissant',
    SortMode.mieuxNotes: 'Mieux notés',
  };

  @override
  void initState() {
    super.initState();
    store.addListener(_onStore);
    timer = Timer(const Duration(milliseconds: 600), () {
      setState(() => loading = false);
    });
  }

  // Reconstruit seulement si la catégorie a changé
  void _onStore() {
    if (store.shopCategory != category) {
      setState(() => category = store.shopCategory);
    }
  }

  @override
  void dispose() {
    store.removeListener(_onStore);
    timer.cancel();
    search.dispose();
    super.dispose();
  }

  // Filtre par catégorie, puis recherche, puis tri
  List<Product> get _visible {
    final c = category;
    final liste = c == null ? products : byCategory(products, c);
    return sortProducts(
      searchProducts(liste, search.text),
      sort,
      price: priceNow,
      rating: store.ratingOf,
    );
  }

  void _reset() {
    setState(() {
      search.clear();
      sort = SortMode.defaut;
    });
    store.selectCategory(null);
  }

  @override
  Widget build(BuildContext context) {
    final visibles = _visible;
    final moinsCher = cheapest(visibles);

    return Scaffold(
      appBar: AppBar(
        title: const Text('La boutique'),
        actions: const [CartButton()],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
            child: TextField(
              controller: search,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Harissa, Nabeul, cadeau…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Effacer',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(search.clear),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 64,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.l,
                vertical: AppSpacing.m,
              ),
              children: [
                CategoryChip(
                  label: 'Tout',
                  icon: Icons.apps,
                  selected: category == null,
                  onTap: () => store.selectCategory(null),
                ),
                for (final c in categories(products))
                  CategoryChip(
                    label: categoryLabel(c),
                    icon: iconForCategory(c),
                    selected: category == c,
                    onTap: () => store.selectCategory(c),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.l,
              end: AppSpacing.s,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    moinsCher == null
                        ? '0 produit'
                        : '${visibles.length} produit(s) · '
                              'dès ${formatPrice(priceNow(moinsCher))}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                PopupMenuButton<SortMode>(
                  tooltip: 'Trier',
                  initialValue: sort,
                  onSelected: (mode) => setState(() => sort = mode),
                  itemBuilder: (_) => [
                    for (final mode in SortMode.values)
                      PopupMenuItem(
                        value: mode,
                        child: Text(sortLabels[mode]!),
                      ),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s),
                    child: Row(
                      children: [
                        const Icon(Icons.swap_vert, size: 18),
                        const SizedBox(width: AppSpacing.xs),
                        Text(sortLabels[sort]!),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: loading
                ? const ShimmerGrid()
                : visibles.isEmpty
                ? EmptyState(
                    icon: Icons.search_off,
                    title: 'Rien trouvé',
                    message:
                        'Le marchand a fouillé partout… '
                        'Essayez un autre mot.',
                    buttonLabel: 'Tout afficher',
                    onPressed: _reset,
                  )
                : GridView.builder(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.l,
                      AppSpacing.s,
                      AppSpacing.l,
                      MediaQuery.paddingOf(context).bottom +
                          88, // bouton du chat
                    ),
                    gridDelegate: productGridDelegate,
                    itemCount: visibles.length,
                    itemBuilder: (context, i) => StaggeredItem(
                      // la clé change avec le filtre : l'animation rejoue
                      key: ValueKey('$category-$sort-${visibles[i].id}'),
                      index: i,
                      child: ProductTile(
                        product: visibles[i],
                        heroPrefix: 'shop',
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
