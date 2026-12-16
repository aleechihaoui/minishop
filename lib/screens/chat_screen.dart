import 'dart:async';

import 'package:flutter/material.dart';

import '../chat/bot_rules.dart';
import '../chat/chat_message.dart';
import '../data/products_data.dart';
import '../store.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../widgets/cart_button.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/typing_dots.dart';

// Avatar du marchand
const siLamineAvatar = CircleAvatar(
  backgroundColor: AppColors.terracotta,
  child: Text('👳🏽‍♂️', style: TextStyle(fontSize: 20)),
);

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final field = TextEditingController();
  Timer? timer;
  ChatMessage? pending; // réponse en cours "d'écriture"

  @override
  void initState() {
    super.initState();
    if (store.chat.isEmpty) store.chat.add(welcomeMessage);
  }

  @override
  void dispose() {
    timer?.cancel();
    // si on ferme pendant qu'il écrit, la réponse n'est pas perdue
    final reponse = pending;
    if (reponse != null) store.chat.add(reponse);
    field.dispose();
    super.dispose();
  }

  void _send(String text) {
    final question = text.trim();
    if (question.isEmpty || pending != null) return;
    field.clear();

    final reponse = botReply(
      question,
      products,
      cartLines: [
        for (final p in store.cartProducts)
          '${store.quantity(p.id)} × ${p.title}',
        for (final b in store.boxes) b.name,
      ],
      cartTotal: store.totals.total,
    );
    setState(() {
      store.chat.add(ChatMessage(question, fromUser: true));
      pending = reponse;
    });
    timer = Timer(const Duration(milliseconds: 900), () {
      setState(() {
        store.chat.add(reponse);
        pending = null;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final ecrit = pending != null;
    // liste inversée : l'index 0 est le dernier message, en bas
    final messages = store.chat.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            siLamineAvatar,
            SizedBox(width: AppSpacing.m),
            Flexible(child: Text('Si Lamine', overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: const [CartButton()],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                reverse: true,
                padding: const EdgeInsets.all(AppSpacing.l),
                itemCount: messages.length + (ecrit ? 1 : 0),
                itemBuilder: (context, i) {
                  if (ecrit && i == 0) return const TypingDots();
                  return ChatBubble(message: messages[ecrit ? i - 1 : i]);
                },
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
                children: [
                  for (final s in suggestions)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: AppSpacing.s,
                      ),
                      child: ActionChip(
                        label: Text(s),
                        onPressed: () => _send(s),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.m),
              child: TextField(
                controller: field,
                textInputAction: TextInputAction.send,
                onSubmitted: _send,
                decoration: InputDecoration(
                  hintText: 'Écrivez à Si Lamine…',
                  suffixIcon: IconButton(
                    tooltip: 'Envoyer',
                    icon: const Icon(Icons.send_rounded),
                    onPressed: () => _send(field.text),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
