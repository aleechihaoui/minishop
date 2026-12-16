// Un message de la conversation avec Si Lamine
class ChatMessage {
  final bool fromUser;
  final String text;
  final List<int> productIds; // mini-cartes produit à afficher
  final String? boxId; // box recommandée

  const ChatMessage(
    this.text, {
    this.fromUser = false,
    this.productIds = const [],
    this.boxId,
  });
}
