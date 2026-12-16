class Product {
  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double? oldPrice; // ancien prix : non null = produit en promo
  final double? rating;
  final int stock;
  final String? thumbnail;
  final String origin; // ville d'origine
  final String artisan;
  final List<String> tags;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.origin,
    required this.artisan,
    this.oldPrice,
    this.rating, // optionnel : vaut null si on ne le donne pas
    this.stock = 0, // optionnel : vaut 0 par défaut
    this.thumbnail,
    this.tags = const [],
  });

  bool get inStock => stock > 0; // un getter : se lit comme un attribut

  bool get lowStock => stock > 0 && stock <= 2;

  // Pourcentage de réduction (0 s'il n'y a pas de promo)
  int get discountPercent {
    final ancien = oldPrice;
    if (ancien == null || ancien <= price) return 0;
    return ((ancien - price) / ancien * 100).round();
  }

  String get formattedPrice => formatPrice(price);
}

// Format français : 12,50 DT
String formatPrice(double value) =>
    '${value.toStringAsFixed(2).replaceAll('.', ',')} DT';
