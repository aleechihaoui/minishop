// Les réponses de Si Lamine : des règles sur des mots-clés, pas d'IA.
// Ce fichier est en Dart pur pour être facile à expliquer et à tester.
import '../models/product.dart';
import '../utils/cart_utils.dart';
import '../utils/catalog_utils.dart';
import '../utils/flash_sale.dart';
import 'chat_message.dart';

const List<String> suggestions = [
  'Cadeau moins de 50 DT',
  'Une box pour un mariage',
  'Recette avec la harissa',
  'La livraison ?',
  'Mon panier',
];

const welcomeMessage = ChatMessage(
  'Marhba bik ! Je suis Si Lamine, le guide du souk. '
  'Demandez-moi un produit, une idée cadeau ou une recette.',
);

// Découpe un texte en mots sans accents : "Aïd !" donne [aid]
List<String> _words(String text) =>
    normalize(text)
        .split(RegExp(r'[^a-z0-9]+'))
        .where((m) => m.isNotEmpty)
        .toList();

// Vrai si un mot du message commence par une des racines
bool _has(List<String> words, List<String> roots) =>
    words.any((w) => roots.any(w.startsWith));

const _recipes = {
  'harissa':
      'Astuce : délayez la harissa dans un filet d\'huile d\'olive, '
      'ajoutez une pincée de carvi et servez avec du pain tabouna.',
  'datte':
      'Recette : dénoyautez les dattes, glissez une amande dedans et '
      'servez avec un verre de lait, comme au ftour.',
  'huile':
      'Astuce : gardez l\'huile d\'olive à l\'abri de la lumière. '
      'Au petit-déjeuner, mélangez-la à la bsissa !',
  'fleur':
      'Astuce : une cuillère d\'eau de fleur d\'oranger dans le café, '
      'et c\'est tout Nabeul dans la tasse.',
};

// La réponse de Si Lamine à un message
ChatMessage botReply(
  String message,
  List<Product> products, {
  List<String> cartLines = const [],
  double cartTotal = 0,
  DateTime? now,
}) {
  final m = _words(message);
  final date = now ?? DateTime.now();
  String prix(Product p) => formatPrice(priceAt(p, date));

  // --- Questions sur la boutique ---
  if (_has(m, ['panier'])) {
    return ChatMessage(
      cartLines.isEmpty
          ? 'Votre couffin est encore vide. Je vous conseille les dattes !'
          : 'Dans votre couffin : ${cartLines.join(', ')}. '
                'Total : ${formatPrice(cartTotal)}.',
    );
  }
  if (_has(m, ['livr'])) {
    return ChatMessage(
      'La livraison coûte ${formatPrice(shippingFee)}, '
      'et elle est gratuite dès ${formatPrice(freeShippingThreshold)}. '
      'Dans toute la Tunisie !',
    );
  }
  if (_has(m, ['paie', 'paye', 'carte'])) {
    return const ChatMessage(
      'On paie à la livraison, en espèces. Rien à payer en ligne.',
    );
  }
  if (_has(m, ['promo', 'code', 'reduc', 'remise'])) {
    final codes = [for (final c in promoCodes.entries) '${c.key} (${c.value})']
        .join(' et ');
    return ChatMessage(
      'Entre nous : $codes. '
      'Et tentez la roue de la chance, une fois par jour.',
    );
  }

  // --- Recettes et astuces ---
  if (_has(m, ['recette', 'astuce', 'comment', 'cuisin', 'utilis'])) {
    for (final r in _recipes.entries) {
      if (_has(m, [r.key])) return ChatMessage(r.value);
    }
    return const ChatMessage(
      'Je connais des astuces sur la harissa, les '
      'dattes, l\'huile d\'olive et l\'eau de fleur d\'oranger.',
    );
  }

  // --- Idées cadeaux selon un budget ---
  final budget = RegExp(r'\d+').firstMatch(message);
  if (_has(m, ['cadeau', 'offrir', 'budget', 'idee']) ||
      (budget != null && _has(m, ['moins', 'dt', 'dinar']))) {
    if (budget == null) {
      return const ChatMessage(
        'Avec plaisir ! Quel budget ? Par exemple : « moins de 50 DT ».',
      );
    }
    final max = double.parse(budget[0]!);
    final choix = sortProducts(
      products.where((p) => p.inStock && priceAt(p, date) <= max).toList(),
      SortMode.mieuxNotes,
    ).take(3);
    return choix.isEmpty
        ? ChatMessage('Rien sous ${formatPrice(max)}… Montez un peu !')
        : ChatMessage(
            'Voici mes préférés à moins de ${formatPrice(max)} :',
            productIds: [for (final p in choix) p.id],
          );
  }

  // --- Box selon l'occasion (mots entiers : "aid" n'est pas "aide") ---
  String? box;
  if (_has(m, ['ramadan', 'ftour'])) box = 'ramadan';
  if (_has(m, ['mariage', 'mariee', 'outia', 'noces'])) box = 'mariage';
  if (m.contains('aid')) box = 'aid';
  if (_has(m, ['reveillon']) || normalize(message).contains('nouvel an')) {
    box = 'nouvelan';
  }
  if (_has(m, ['box', 'coffret'])) {
    if (m.contains('sud')) box = 'sud';
    if (_has(m, ['jasmin', 'bien'])) box = 'jasmin';
    if (box == null) {
      return const ChatMessage(
        'J\'ai six box : Nouvel An, Ramadan, Aïd, '
        'Mariage, Saveurs du Sud et Jasmin. Pour quelle occasion ?',
      );
    }
  }
  if (box != null) {
    return ChatMessage(
      'Pour ça, j\'ai exactement ce qu\'il faut :',
      boxId: box,
    );
  }

  // --- Un produit cité par son nom ---
  // score = nombre de mots du titre retrouvés dans le message
  int score(Product p) =>
      _words(p.title)
          .where((t) => t.length >= 4 && !['sidi', 'said'].contains(t))
          .where((t) => m.any((w) => w == t || w == '${t}s' || '${w}s' == t))
          .length;
  final meilleur = products.fold(
    0,
    (max, p) => score(p) > max ? score(p) : max,
  );
  if (meilleur > 0) {
    final trouves = products
        .where((p) => score(p) == meilleur)
        .take(3)
        .toList();
    if (trouves.length > 1) {
      return ChatMessage(
        'J\'en ai plusieurs, regardez :',
        productIds: [for (final p in trouves) p.id],
      );
    }
    final p = trouves.first;
    final stock = p.inStock ? 'il m\'en reste ${p.stock}' : 'il est épuisé';
    return ChatMessage(
      '${p.title} : ${prix(p)}, $stock. '
      'Fait à ${p.origin} par ${p.artisan}.',
      productIds: [p.id],
    );
  }

  // --- Les produits d'une ville ---
  final ville = products
      .where((p) => normalize(message).contains(normalize(p.origin)))
      .toList();
  if (ville.isNotEmpty) {
    return ChatMessage(
      'Voici ce qui vient de ${ville.first.origin} :',
      productIds: [for (final p in ville.take(3)) p.id],
    );
  }

  // --- Politesse ---
  if (_has(m, ['bonjour', 'salut', 'salem', 'aslema', 'marhba', 'bonsoir'])) {
    return const ChatMessage(
      'Aslema ! Labès ? Qu\'est-ce qui vous ferait plaisir ?',
    );
  }
  if (_has(m, ['merci', 'yaishek', 'yaichek'])) {
    return const ChatMessage(
      'Yaishek ! Le souk est toujours ouvert pour vous.',
    );
  }

  return const ChatMessage(
    'Smahni, je n\'ai pas compris. Essayez un nom de '
    'produit, « cadeau moins de 50 DT » ou « box mariage ».',
  );
}
