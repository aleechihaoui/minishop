import '../models/product.dart';

// Garde seulement les produits de la catégorie demandée
List<Product> byCategory(List<Product> products, String category) {
  List<Product> resultat = [];
  for (final p in products) {
    if (p.category == category) {
      resultat.add(p);
    }
  }
  return resultat;
}

// Additionne les prix, puis divise par le nombre de produits
double averagePrice(List<Product> products) {
  if (products.isEmpty) return 0;
  double total = 0;
  for (final p in products) {
    total += p.price;
  }
  return total / products.length;
}

// Retourne le produit le moins cher, ou null si la liste est vide
Product? cheapest(List<Product> products) {
  if (products.isEmpty) return null;
  Product minimum = products[0];
  for (final p in products) {
    if (p.price < minimum.price) {
      minimum = p;
    }
  }
  return minimum;
}

// Retourne la liste des catégories, sans doublon
List<String> categories(List<Product> products) {
  List<String> resultat = [];
  for (final p in products) {
    if (!resultat.contains(p.category)) {
      resultat.add(p.category);
    }
  }
  return resultat;
}

// Ordres de tri proposés dans la boutique
enum SortMode { defaut, prixCroissant, prixDecroissant, mieuxNotes }

// Met en minuscules et enlève les accents : "Épices" devient "epices"
String normalize(String texte) {
  const accents = {
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'à': 'a',
    'â': 'a',
    'î': 'i',
    'ï': 'i',
    'ô': 'o',
    'ù': 'u',
    'û': 'u',
    'ç': 'c',
  };
  var resultat = texte.toLowerCase();
  accents.forEach((avec, sans) => resultat = resultat.replaceAll(avec, sans));
  return resultat;
}

// Cherche dans le nom, la ville, l'artisan, la catégorie et les tags
List<Product> searchProducts(List<Product> products, String recherche) {
  final mot = normalize(recherche.trim());
  if (mot.isEmpty) return products;
  return products.where((p) {
    final texte =
        '${p.title} ${p.origin} ${p.artisan} ${p.category} '
        '${p.tags.join(' ')}';
    return normalize(texte).contains(mot);
  }).toList();
}

// Retourne une copie triée (la liste d'origine n'est pas modifiée)
// (price et rating permettent de trier sur le prix flash et les avis)
List<Product> sortProducts(
  List<Product> products,
  SortMode mode, {
  double Function(Product)? price,
  double? Function(Product)? rating,
}) {
  double prix(Product p) => price?.call(p) ?? p.price;
  double note(Product p) => (rating == null ? p.rating : rating(p)) ?? 0;
  final copie = [...products];
  switch (mode) {
    case SortMode.defaut:
      break;
    case SortMode.prixCroissant:
      copie.sort((a, b) => prix(a).compareTo(prix(b)));
    case SortMode.prixDecroissant:
      copie.sort((a, b) => prix(b).compareTo(prix(a)));
    case SortMode.mieuxNotes:
      // un produit sans note passe à la fin
      copie.sort((a, b) => note(b).compareTo(note(a)));
  }
  return copie;
}

// Retrouve un produit par son identifiant (null s'il n'existe pas)
Product? findProduct(List<Product> products, int id) {
  for (final p in products) {
    if (p.id == id) return p;
  }
  return null;
}
