import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../chat/chat_message.dart';
import '../data/boxes_data.dart';
import '../data/products_data.dart';
import '../models/product.dart';
import '../screens/box_detail_screen.dart';
import '../store.dart';
import '../theme/app_dimens.dart';
import '../utils/catalog_utils.dart';
import '../utils/flash_sale.dart';
import 'product_image.dart';
import 'product_tile.dart';

// Une bulle, suivie des éventuelles mini-cartes
class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final moi = message.fromUser;
    final boxId = message.boxId;
    const rond = Radius.circular(AppRadius.m);

    return Column(
      crossAxisAlignment: moi
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: AppSpacing.s),
          padding: const EdgeInsets.all(AppSpacing.m),
          constraints: const BoxConstraints(maxWidth: 280),
          decoration: BoxDecoration(
            color: moi ? colors.primary : colors.surfaceContainer,
            // le coin "pointu" indique qui parle
            borderRadius: BorderRadiusDirectional.only(
              topStart: rond,
              topEnd: rond,
              bottomStart: moi ? rond : Radius.zero,
              bottomEnd: moi ? Radius.zero : rond,
            ),
          ),
          child: Text(
            message.text,
            style: TextStyle(color: moi ? colors.onPrimary : colors.onSurface),
          ),
        ),
        for (final id in message.productIds)
          _ProductCard(product: findProduct(products, id)!),
        if (boxId != null)
          Card(
            child: ListTile(
              leading: Icon(boxById(boxId).icon, color: colors.secondary),
              title: Text(boxById(boxId).name),
              subtitle: Text(boxById(boxId).tagline),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BoxDetailScreen(box: boxById(boxId)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// Mini-carte produit avec "Voir" et "Ajouter au panier"
class _ProductCard extends StatelessWidget {
  final Product product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: Card(
        margin: const EdgeInsets.only(top: AppSpacing.s),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s),
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) => Column(
              children: [
                Row(
                  children: [
                    SizedBox.square(
                      dimension: 56,
                      child: ProductImage(product: product),
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Text(
                        '${product.title}\n${formatPrice(priceNow(product))}',
                      ),
                    ),
                  ],
                ),
                OverflowBar(
                  children: [
                    TextButton(
                      // le préfixe évite deux Hero identiques
                      onPressed: () =>
                          openProduct(context, product, 'chat-${product.id}'),
                      child: const Text('Voir'),
                    ),
                    TextButton(
                      onPressed: store.canAdd(product)
                          ? () {
                              HapticFeedback.mediumImpact();
                              store.addToCart(product);
                            }
                          : null,
                      child: const Text('Ajouter au panier'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
