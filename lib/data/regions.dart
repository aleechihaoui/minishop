// Données de la carte des régions

// Une ville sur la carte (coordonnées GPS : longitude, latitude)
class Region {
  final String name; // doit correspondre au champ `origin` des produits
  final String arabic; // nom en arabe
  final double lon;
  final double lat;
  // étiquette à gauche du point, pour éviter les chevauchements
  final bool labelLeft;

  const Region(
    this.name,
    this.arabic,
    this.lon,
    this.lat, {
    this.labelLeft = false,
  });
}

// Tunis, Ariana, Sidi Bou Saïd et Sejnane sont très proches : leurs points sont
// légèrement écartés pour rester cliquables (la carte est stylisée).
const regions = [
  Region('Sejnane', 'سجنان', 9.05, 37.0, labelLeft: true),
  Region('Ariana', 'أريانة', 10.10, 37.02, labelLeft: true),
  Region('Sidi Bou Saïd', 'سيدي بوسعيد', 10.45, 36.92),
  Region('Tunis', 'تونس', 10.10, 36.74, labelLeft: true),
  Region('Béja', 'باجة', 9.18, 36.62, labelLeft: true),
  Region('Zaghouan', 'زغوان', 10.14, 36.36, labelLeft: true),
  Region('Nabeul', 'نابل', 10.73, 36.45),
  Region('Sousse', 'سوسة', 10.60, 35.83),
  Region('Kairouan', 'القيروان', 10.06, 35.68, labelLeft: true),
  Region('Mahdia', 'المهدية', 11.04, 35.50),
  Region('Kasserine', 'القصرين', 8.84, 35.17),
  Region('Sfax', 'صفاقس', 10.74, 34.74),
  Region('Tozeur', 'توزر', 8.13, 33.92),
  Region('Gabès', 'قابس', 10.08, 33.88, labelLeft: true),
  Region('Djerba', 'جربة', 10.90, 33.77),
];

// Contour simplifié de la Tunisie continentale (longitude, latitude)
const tunisiaOutline = <(double, double)>[
  (8.60, 36.95), // Tabarka
  (9.30, 37.15),
  (9.87, 37.33), // Bizerte
  (10.20, 37.18),
  (10.20, 37.02),
  (10.33, 36.85), // golfe de Tunis
  (10.50, 36.72),
  (10.65, 36.88),
  (11.05, 37.08), // cap Bon
  (11.10, 36.85), // Kélibia
  (10.78, 36.47), // Nabeul
  (10.58, 36.38), // Hammamet
  (10.50, 36.03),
  (10.66, 35.83), // Sousse
  (10.86, 35.76), // Monastir
  (11.08, 35.50), // Mahdia
  (11.12, 35.23), // Chebba
  (10.78, 34.74), // Sfax
  (10.42, 34.42),
  (10.12, 34.28), // Skhira
  (10.08, 33.92), // Gabès
  (10.40, 33.65),
  (10.75, 33.55),
  (11.10, 33.50), // Zarzis
  (11.30, 33.20), // Ben Gardane
  (11.57, 33.17), // frontière libyenne
  (11.45, 32.50),
  (10.70, 31.95), // Dehiba
  (10.25, 31.40),
  (9.50, 30.23), // pointe sud
  (9.05, 31.00),
  (8.35, 32.20),
  (7.60, 33.20),
  (7.50, 33.90), // Nefta
  (7.80, 34.30),
  (8.25, 34.65),
  (8.30, 35.40),
  (8.35, 36.00),
  (8.45, 36.50), // Ghardimaou
];

// Île de Djerba
const djerbaOutline = <(double, double)>[
  (10.72, 33.86),
  (10.86, 33.92),
  (11.05, 33.83),
  (11.08, 33.70),
  (10.95, 33.62),
  (10.76, 33.69),
];

// Nom arabe d'une ville, ou null si elle n'est pas sur la carte
String? arabicName(String city) {
  for (final r in regions) {
    if (r.name == city) return r.arabic;
  }
  return null;
}
