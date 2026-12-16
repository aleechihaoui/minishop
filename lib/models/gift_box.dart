// Emballages proposés pour une box, avec leur prix
enum Packaging {
  couffin('Couffin en alfa', 8),
  olivier('Boîte en bois d\'olivier', 18),
  kraft('Coffret en carton kraft', 4);

  const Packaging(this.label, this.price);

  final String label;
  final double price;
}

const int minBoxItems = 3;
const int maxBoxItems = 6;
const double boxDiscount = 0.15;

// Somme des articles - 15 % + emballage
double boxPrice(List<double> prices, Packaging packaging) {
  final somme = prices.fold<double>(0, (total, p) => total + p);
  return somme * (1 - boxDiscount) + packaging.price;
}

// Une box personnalisée placée dans le panier (un seul article)
class CartBox {
  final String id; // unique, pour la distinguer des autres
  final String name;
  final List<int> productIds;
  final Packaging packaging;
  final String message;

  const CartBox({
    required this.id,
    required this.name,
    required this.productIds,
    required this.packaging,
    this.message = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'productIds': productIds,
    'packaging': packaging.name,
    'message': message,
  };

  factory CartBox.fromJson(Map<String, dynamic> json) => CartBox(
    id: json['id'] as String,
    name: json['name'] as String,
    productIds: (json['productIds'] as List).cast<int>(),
    packaging: Packaging.values.byName(json['packaging'] as String),
    message: json['message'] as String,
  );
}
