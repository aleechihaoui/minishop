// Une ligne de commande garde le prix payé au moment de l'achat
class OrderLine {
  final String title;
  final int quantity;
  final double price;

  const OrderLine(this.title, this.quantity, this.price);

  Map<String, dynamic> toJson() => {
    'title': title,
    'quantity': quantity,
    'price': price,
  };

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    json['title'] as String,
    json['quantity'] as int,
    (json['price'] as num).toDouble(),
  );
}

class Order {
  final DateTime date;
  final List<OrderLine> lines;
  final double total;
  final String name;
  final String phone;
  final String address;
  final String governorate;

  const Order({
    required this.date,
    required this.lines,
    required this.total,
    required this.name,
    required this.phone,
    required this.address,
    required this.governorate,
  });

  // Numéro affiché à la cliente
  String get number => 'MS-${date.millisecondsSinceEpoch % 1000000}';

  // Conversion en JSON pour la sauvegarde sur le téléphone
  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'lines': [for (final l in lines) l.toJson()],
    'total': total,
    'name': name,
    'phone': phone,
    'address': address,
    'governorate': governorate,
  };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    date: DateTime.parse(json['date'] as String),
    lines: [
      for (final l in json['lines'] as List)
        OrderLine.fromJson(l as Map<String, dynamic>),
    ],
    total: (json['total'] as num).toDouble(),
    name: json['name'] as String,
    phone: json['phone'] as String,
    address: json['address'] as String,
    governorate: json['governorate'] as String,
  );
}
