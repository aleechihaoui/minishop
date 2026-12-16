import 'package:flutter/material.dart';

// Apparition en cascade : chaque carte attend un peu plus que la précédente
class StaggeredItem extends StatelessWidget {
  final int index;
  final Widget child;

  const StaggeredItem({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    final attente = 70 * (index < 8 ? index : 0);
    final total = 400 + attente;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      // Interval : rien ne bouge pendant la partie "attente"
      curve: Interval(attente / total, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 30 * (1 - t)),
          child: child,
        ),
      ),
    );
  }
}
