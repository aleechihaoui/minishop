// Un avis laissé par la cliente
class Review {
  final int productId;
  final int stars; // de 1 à 5
  final String text;
  final DateTime date;

  const Review(this.productId, this.stars, this.text, this.date);

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'stars': stars,
    'text': text,
    'date': date.toIso8601String(),
  };

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    json['productId'] as int,
    json['stars'] as int,
    json['text'] as String,
    DateTime.parse(json['date'] as String),
  );
}

// Moyenne de la note du catalogue (comptée comme un avis) et des nouveaux avis
double? averageRating(double? base, List<int> stars) {
  final notes = [?base, ...stars];
  if (notes.isEmpty) return null;
  return notes.fold<double>(0, (somme, n) => somme + n) / notes.length;
}
