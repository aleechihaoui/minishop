import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:minishop/data/products_data.dart';
import 'package:minishop/store.dart';
import 'package:minishop/utils/cart_utils.dart';
import 'package:minishop/utils/catalog_utils.dart';

void main() {
  test('catalog_utils : catégories, moins cher, prix moyen', () {
    expect(categories(products).length, 7);
    expect(byCategory(products, 'poterie').length, 3);
    expect(cheapest(products)!.price, 8);
    expect(averagePrice([]), 0);
  });

  test('total du panier avec les codes promo', () {
    expect(computeTotals(100, null).total, 107); // 100 + 7 de livraison
    expect(computeTotals(100, 'SOUK10').total, 97);
    expect(computeTotals(100, 'JASMIN').total, 100);
    expect(computeTotals(150, null).total, 150); // livraison gratuite
  });

  test('suivi de commande : une étape par minute', () {
    final date = DateTime(2026, 1, 1, 12);
    int apres(int s) => orderStep(date, date.add(Duration(seconds: s)));
    expect([apres(10), apres(70), apres(500)], [0, 1, 2]);
  });

  test('téléphone tunisien', () {
    expect(isTunisianPhone('22123456'), isTrue);
    expect(isTunisianPhone('12345678'), isFalse);
    expect(isTunisianPhone('2212345'), isFalse);
  });

  test('la sauvegarde est relue après un redémarrage', () async {
    SharedPreferences.setMockInitialValues({});
    final avant = Store();
    await avant.load();
    avant
      ..toggleTheme()
      ..toggleFavorite(3)
      ..addToCart(products.first)
      ..applyPromo('souk10');
    avant.placeOrder(
      name: 'Test',
      phone: '22123456',
      address: 'Rue',
      governorate: 'Tunis',
    );
    avant.addToCart(products.first);

    // un nouveau Store simule la réouverture de l'application
    final apres = Store();
    await apres.load();
    expect(apres.themeMode, ThemeMode.dark);
    expect(apres.favorites, {3});
    expect(apres.cart, {products.first.id: 1});
    expect(apres.orders.single.governorate, 'Tunis');
    expect(apres.promo, isNull); // effacé par la commande
  });
}
