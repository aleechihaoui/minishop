import 'package:flutter/material.dart';

// Transition entre les pages : fondu + léger glissement
class FadeSlideTransitions extends PageTransitionsBuilder {
  const FadeSlideTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final courbe = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: courbe,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(courbe),
        child: child,
      ),
    );
  }
}
