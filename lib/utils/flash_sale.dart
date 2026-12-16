import '../models/product.dart';

// Prix "vente flash" fixés par la boutique (identifiant -> prix)
const Map<int, double> flashPrices = {
  3: 36, // planche en olivier
  4: 42, // plat de Nabeul
  8: 24, // fouta
  10: 24, // huile d'olive
  12: 39, // miel
  14: 10, // harissa
  16: 12, // eau de fleur d'oranger
  19: 13, // makroudh
  21: 6, // savon
};

// Les 3 produits du jour : le même résultat toute la journée
List<int> flashIds(DateTime now) {
  final jour = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(2026, 1, 1)).inDays;
  final ids = flashPrices.keys.toList();
  return [for (var i = 0; i < 3; i++) ids[(jour * 3 + i) % ids.length]];
}

// Prix à payer à l'instant donné (réduit si le produit est en flash)
double priceAt(Product p, DateTime now) =>
    flashIds(now).contains(p.id) ? flashPrices[p.id]! : p.price;

double priceNow(Product p) => priceAt(p, DateTime.now());

// Temps restant jusqu'à minuit
Duration untilMidnight(DateTime now) =>
    DateTime(now.year, now.month, now.day + 1).difference(now);
