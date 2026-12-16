import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/product.dart';
import '../store.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import 'rating_stars.dart';

// Liste des avis et formulaire pour en ajouter un
class ReviewSection extends StatefulWidget {
  final Product product;

  const ReviewSection({super.key, required this.product});

  @override
  State<ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<ReviewSection> {
  final text = TextEditingController();
  int stars = 0; // 0 = pas encore choisi

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  void _send() {
    HapticFeedback.lightImpact();
    store.addReview(widget.product.id, stars, text.text.trim());
    text.clear();
    FocusScope.of(context).unfocus();
    setState(() => stars = 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Avis', style: theme.textTheme.titleLarge),
        Row(
          children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                tooltip: '$i étoile(s)',
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(() => stars = i),
                icon: Icon(
                  i <= stars ? Icons.star_rounded : Icons.star_border_rounded,
                  color: AppColors.or,
                  size: 30,
                ),
              ),
          ],
        ),
        TextField(
          controller: text,
          maxLength: 160,
          decoration: const InputDecoration(hintText: 'Votre avis…'),
        ),
        // le bouton reste grisé tant qu'aucune étoile n'est choisie
        FilledButton(
          onPressed: stars == 0 ? null : _send,
          child: const Text('Publier mon avis'),
        ),
        ListenableBuilder(
          listenable: store,
          builder: (context, _) => Column(
            children: [
              for (final r in store.reviewsOf(widget.product.id))
                Card(
                  margin: const EdgeInsets.only(top: AppSpacing.m),
                  child: ListTile(
                    title: RatingStars(rating: r.stars.toDouble()),
                    subtitle: Text(
                      r.text.isEmpty ? 'Sans commentaire' : r.text,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
