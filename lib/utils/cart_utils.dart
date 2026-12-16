// Calculs du panier et des commandes (Dart pur : faciles à tester)

const double freeShippingThreshold = 150; // livraison gratuite dès 150 DT
const double shippingFee = 7;

// Les codes promo reconnus, avec leur explication
const Map<String, String> promoCodes = {
  'SOUK10': '-10 % sur les articles',
  'JASMIN': 'Livraison offerte',
};

class CartTotals {
  final double subtotal; // somme des articles
  final double discount;
  final double shipping;

  const CartTotals(this.subtotal, this.discount, this.shipping);

  double get total => subtotal - discount + shipping;
}

CartTotals computeTotals(double subtotal, String? promo) {
  final remise = promo == 'SOUK10' ? subtotal * 0.10 : 0.0;
  // le seuil se compare au montant avant le code promo
  final gratuite =
      subtotal == 0 || subtotal >= freeShippingThreshold || promo == 'JASMIN';
  return CartTotals(subtotal, remise, gratuite ? 0 : shippingFee);
}

// Étape d'une commande : 0 Préparée, 1 Expédiée, 2 Livrée (1 min par étape)
int orderStep(DateTime date, DateTime now) =>
    now.difference(date).inMinutes.clamp(0, 2);

// Numéro tunisien : 8 chiffres, commençant par 2, 3, 4, 5, 7 ou 9
bool isTunisianPhone(String value) =>
    RegExp(r'^[234579]\d{7}$').hasMatch(value);
