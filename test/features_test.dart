import 'package:flutter_test/flutter_test.dart';

import 'package:minishop/chat/bot_rules.dart';
import 'package:minishop/data/boxes_data.dart';
import 'package:minishop/data/products_data.dart';
import 'package:minishop/models/gift_box.dart';
import 'package:minishop/models/review.dart';
import 'package:minishop/store.dart';
import 'package:minishop/utils/flash_sale.dart';

void main() {
  test('prix d\'une box : somme - 15 % + emballage', () {
    expect(boxPrice([20, 30, 50], Packaging.couffin), closeTo(93, 0.001));
    expect(boxPrice([100], Packaging.kraft), closeTo(89, 0.001));
  });

  test('les box d\'origine sont valides et disponibles', () {
    for (final box in boxTemplates) {
      expect(box.productIds.toSet().length, 4, reason: box.name);
      for (final id in box.productIds) {
        expect(products.firstWhere((p) => p.id == id).inStock, isTrue);
      }
    }
  });

  test('vente flash : stable dans la journée, prix normal sinon', () {
    final matin = DateTime(2026, 3, 10, 8);
    final soir = DateTime(2026, 3, 10, 23, 59);
    expect(flashIds(matin), flashIds(soir));
    expect(flashIds(matin).toSet().length, 3);
    expect(flashIds(DateTime(2026, 3, 11)), isNot(flashIds(matin)));

    final enFlash = products.firstWhere((p) => p.id == flashIds(matin).first);
    expect(priceAt(enFlash, matin), flashPrices[enFlash.id]);
    expect(priceAt(enFlash, matin), lessThan(enFlash.price));
    // le lendemain, le prix normal revient
    expect(priceAt(enFlash, DateTime(2026, 3, 11)), enFlash.price);
    expect(untilMidnight(soir), const Duration(minutes: 1));
  });

  test('une box réserve du stock', () {
    final store = Store();
    final rare = products.firstWhere((p) => p.stock == 2);
    final box = CartBox(
      id: 'a',
      name: 'Test',
      productIds: [rare.id],
      packaging: Packaging.kraft,
    );
    expect(store.addToCart(rare), isTrue);
    expect(store.addBox(box), isTrue);
    expect(store.addToCart(rare), isFalse);
    expect(store.addBox(box), isFalse);
    expect(store.cartCount, 2);
  });

  test('la note moyenne se recalcule', () {
    expect(averageRating(null, []), isNull);
    expect(averageRating(null, [4]), 4);
    expect(averageRating(5, [2, 2]), 3);
  });

  test('réponses de Si Lamine', () {
    expect(botReply('harissa', products).productIds, [14]);
    expect(
      botReply('Recette avec la harissa', products).text,
      contains('carvi'),
    );
    final cadeau = botReply(
      'cadeau moins de 20 DT',
      products,
      now: DateTime(2026, 3, 10),
    );
    expect(cadeau.productIds, isNotEmpty);
    for (final id in cadeau.productIds) {
      final p = products.firstWhere((p) => p.id == id);
      expect(priceAt(p, DateTime(2026, 3, 10)), lessThanOrEqualTo(20));
    }
    expect(botReply('Une box pour un mariage', products).boxId, 'mariage');
    expect(botReply('pour l\'Aïd', products).boxId, 'aid');
    // "aide" ne doit pas être confondu avec "aïd"
    expect(botReply('à l\'aide', products).boxId, isNull);
    expect(botReply('La livraison ?', products).text, contains('150'));
    expect(botReply('Mon panier', products).text, contains('vide'));
    expect(botReply('blabla', products).text, contains('Smahni'));
  });
}
