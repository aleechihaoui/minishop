import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import '../utils/cart_utils.dart';

// Suivi en 3 étapes qui avance avec le temps (simulation)
class OrderTracker extends StatefulWidget {
  final DateTime date;

  const OrderTracker({super.key, required this.date});

  @override
  State<OrderTracker> createState() => _OrderTrackerState();
}

class _OrderTrackerState extends State<OrderTracker> {
  static const etapes = [
    ('Préparée', Icons.inventory_2_outlined),
    ('Expédiée', Icons.local_shipping_outlined),
    ('Livrée', Icons.home_outlined),
  ];
  Timer? timer;

  @override
  void initState() {
    super.initState();
    // inutile de lancer le chrono si la commande est déjà livrée
    if (orderStep(widget.date, DateTime.now()) < 2) {
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (orderStep(widget.date, DateTime.now()) == 2) t.cancel();
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final etape = orderStep(widget.date, now);
    final secondes = 60 - now.difference(widget.date).inSeconds % 60;

    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < etapes.length; i++) ...[
              // trait qui se remplit entre deux étapes
              if (i > 0)
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: i <= etape ? 1 : 0),
                    duration: const Duration(milliseconds: 700),
                    builder: (context, value, _) =>
                        LinearProgressIndicator(value: value, minHeight: 4),
                  ),
                ),
              AnimatedScale(
                scale: i == etape ? 1.15 : 1,
                duration: AppDurations.normale,
                curve: Curves.easeOutBack,
                child: AnimatedContainer(
                  duration: AppDurations.normale,
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i <= etape
                        ? colors.primary
                        : colors.surfaceContainerHighest,
                  ),
                  child: Icon(
                    etapes[i].$2,
                    size: 22,
                    color: i <= etape ? colors.onPrimary : colors.onSurface,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.s),
        // Expanded : chaque libellé prend un tiers, même sur petit écran
        Row(
          children: [
            for (var i = 0; i < etapes.length; i++)
              Expanded(
                child: Text(
                  etapes[i].$1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: const [
                    TextAlign.start,
                    TextAlign.center,
                    TextAlign.end,
                  ][i],
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s),
        Text(
          etape == 2
              ? 'Colis livré. Bsahtek !'
              : 'Prochaine étape dans $secondes s',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
