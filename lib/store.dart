import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'chat/chat_message.dart';
import 'data/products_data.dart';
import 'models/gift_box.dart';
import 'models/order.dart';
import 'models/product.dart';
import 'models/review.dart';
import 'utils/cart_utils.dart';
import 'utils/catalog_utils.dart';
import 'utils/flash_sale.dart';

// L'état partagé de toute l'application (un seul ChangeNotifier)
class Store extends ChangeNotifier {
  ThemeMode themeMode = ThemeMode.light;
  final Set<int> favorites = {}; // identifiants des produits favoris
  final Map<int, int> cart = {}; // identifiant -> quantité
  final List<CartBox> boxes = []; // box personnalisées du panier
  final List<int> recent = []; // vus récemment, le plus récent d'abord
  final List<Order> orders = []; // la plus récente d'abord
  final List<Review> reviews = [];
  final List<ChatMessage> chat = []; // gardé pendant la session seulement
  String? promo; // code promo appliqué
  String? lastSpin; // jour du dernier tour de roue
  int tab = 0; // onglet affiché
  String? shopCategory; // null = toutes les catégories

  bool isFavorite(int id) => favorites.contains(id);

  int quantity(int id) => cart[id] ?? 0;

  // Unités déjà prises par le panier (articles seuls + box)
  int reserved(int id) =>
      quantity(id) + boxes.where((b) => b.productIds.contains(id)).length;

  bool canAdd(Product p) => reserved(p.id) < p.stock;

  bool get cartIsEmpty => cart.isEmpty && boxes.isEmpty;

  // Nombre total d'articles dans le panier (une box compte pour 1)
  int get cartCount =>
      cart.values.fold(0, (total, q) => total + q) + boxes.length;

  // Les produits présents dans le panier
  List<Product> get cartProducts => [
    for (final id in cart.keys) ?findProduct(products, id),
  ];

  List<Product> productsOf(CartBox box) => [
    for (final id in box.productIds) ?findProduct(products, id),
  ];

  double priceOfBox(CartBox box) =>
      boxPrice([for (final p in productsOf(box)) p.price], box.packaging);

  double get subtotal =>
      cartProducts.fold<double>(
        0,
        (total, p) => total + priceNow(p) * quantity(p.id),
      ) +
      boxes.fold<double>(0, (total, b) => total + priceOfBox(b));

  CartTotals get totals => computeTotals(subtotal, promo);

  void toggleFavorite(int id) {
    // remove renvoie false si l'id n'y était pas : alors on l'ajoute
    if (!favorites.remove(id)) favorites.add(id);
    notifyListeners();
  }

  // Ajoute un article sans dépasser le stock (false si impossible)
  bool addToCart(Product product) {
    if (!canAdd(product)) return false;
    cart[product.id] = quantity(product.id) + 1;
    notifyListeners();
    return true;
  }

  // Change la quantité (entre 0 et le stock) ; 0 retire l'article
  void setQuantity(int id, int value) {
    final product = findProduct(products, id);
    if (product == null) return;
    final libre = product.stock - (reserved(id) - quantity(id));
    final q = value.clamp(0, libre);
    q == 0 ? cart.remove(id) : cart[id] = q;
    notifyListeners();
  }

  void removeFromCart(int id) => setQuantity(id, 0);

  // Une box n'entre au panier que si tous ses articles sont disponibles
  bool addBox(CartBox box) {
    if (!productsOf(box).every(canAdd)) return false;
    boxes.add(box);
    notifyListeners();
    return true;
  }

  void removeBox(CartBox box) {
    boxes.remove(box);
    notifyListeners();
  }

  // Retourne false si le code n'existe pas
  bool applyPromo(String code) {
    final c = code.trim().toUpperCase();
    if (!promoCodes.containsKey(c)) return false;
    promo = c;
    notifyListeners();
    return true;
  }

  void removePromo() {
    promo = null;
    notifyListeners();
  }

  // Transforme le panier en commande, puis le vide
  Order placeOrder({
    required String name,
    required String phone,
    required String address,
    required String governorate,
  }) {
    final order = Order(
      date: DateTime.now(),
      lines: [
        for (final p in cartProducts)
          OrderLine(p.title, quantity(p.id), priceNow(p)),
        for (final b in boxes)
          OrderLine(
            '${b.name} (${productsOf(b).map((p) => p.title).join(', ')})',
            1,
            priceOfBox(b),
          ),
      ],
      total: totals.total,
      name: name,
      phone: phone,
      address: address,
      governorate: governorate,
    );
    orders.insert(0, order);
    cart.clear();
    boxes.clear();
    promo = null;
    notifyListeners();
    return order;
  }

  // --- Avis ---

  List<Review> reviewsOf(int id) =>
      reviews.where((r) => r.productId == id).toList();

  double? ratingOf(Product p) =>
      averageRating(p.rating, [for (final r in reviewsOf(p.id)) r.stars]);

  void addReview(int productId, int stars, String text) {
    reviews.insert(0, Review(productId, stars, text, DateTime.now()));
    notifyListeners();
  }

  // --- Roue de la chance : un tour par jour ---

  String _day(DateTime d) => '${d.year}-${d.month}-${d.day}';

  bool get canSpin => lastSpin != _day(DateTime.now());

  void recordSpin() {
    lastSpin = _day(DateTime.now());
    notifyListeners();
  }

  // --- Navigation ---

  void addRecent(int id) {
    recent.remove(id);
    recent.insert(0, id);
    if (recent.length > 8) recent.removeLast();
    notifyListeners();
  }

  void goToTab(int index) {
    tab = index;
    notifyListeners();
  }

  void selectCategory(String? category) {
    shopCategory = category;
    notifyListeners();
  }

  void openShop([String? category]) {
    shopCategory = category;
    goToTab(1);
  }

  void toggleTheme() {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  // À minuit, les prix flash changent : on rafraîchit les écrans
  Timer? _midnight;

  void watchMidnight() {
    _midnight?.cancel();
    _midnight = Timer(
      untilMidnight(DateTime.now()) + const Duration(seconds: 1),
      () {
        notifyListeners();
        watchMidnight();
      },
    );
  }

  // --- Sauvegarde locale sur le téléphone ---

  SharedPreferences? _prefs;

  // Relit les données au démarrage, puis sauvegarde à chaque changement
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    try {
      final dark = prefs.getBool('dark') ?? false;
      themeMode = dark ? ThemeMode.dark : ThemeMode.light;
      favorites
        ..clear()
        ..addAll((prefs.getStringList('favorites') ?? []).map(int.parse));
      recent
        ..clear()
        ..addAll(
          (prefs.getStringList('recent') ?? [])
              .map(int.parse)
              .where((id) => findProduct(products, id) != null),
        );
      promo = prefs.getString('promo');
      lastSpin = prefs.getString('lastSpin');

      boxes.clear();
      for (final b in jsonDecode(prefs.getString('boxes') ?? '[]') as List) {
        boxes.add(CartBox.fromJson(b as Map<String, dynamic>));
      }

      cart.clear();
      final panier = jsonDecode(prefs.getString('cart') ?? '{}') as Map;
      panier.forEach((cle, q) {
        // setQuantity ignore un produit disparu et respecte le stock
        setQuantity(int.parse(cle as String), q as int);
      });

      orders.clear();
      for (final o in jsonDecode(prefs.getString('orders') ?? '[]') as List) {
        orders.add(Order.fromJson(o as Map<String, dynamic>));
      }

      reviews.clear();
      for (final r in jsonDecode(prefs.getString('reviews') ?? '[]') as List) {
        reviews.add(Review.fromJson(r as Map<String, dynamic>));
      }
    } catch (e) {
      // données abîmées : on démarre avec ce qui a pu être lu
      debugPrint('Sauvegarde illisible : $e');
    }
    removeListener(_save); // évite de l'ajouter deux fois
    addListener(_save);
    notifyListeners();
  }

  void _save() {
    final prefs = _prefs;
    if (prefs == null) return;
    void texte(String cle, String? valeur) =>
        valeur == null ? prefs.remove(cle) : prefs.setString(cle, valeur);

    prefs.setBool('dark', themeMode == ThemeMode.dark);
    prefs.setStringList('favorites', [for (final id in favorites) '$id']);
    prefs.setStringList('recent', [for (final id in recent) '$id']);
    texte(
      'cart',
      jsonEncode({for (final e in cart.entries) '${e.key}': e.value}),
    );
    texte('boxes', jsonEncode([for (final b in boxes) b.toJson()]));
    texte('orders', jsonEncode([for (final o in orders) o.toJson()]));
    texte('reviews', jsonEncode([for (final r in reviews) r.toJson()]));
    texte('promo', promo);
    texte('lastSpin', lastSpin);
  }
}

// Instance unique, utilisée avec ListenableBuilder
final store = Store();
