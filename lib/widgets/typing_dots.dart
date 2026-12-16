import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';

// "Si Lamine écrit…" avec trois points qui sautent
class TypingDots extends StatefulWidget {
  const TypingDots({super.key});

  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.secondary;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.m),
      child: Row(
        children: [
          const Text('Si Lamine écrit'),
          const SizedBox(width: AppSpacing.s),
          AnimatedBuilder(
            animation: controller,
            builder: (context, _) => Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Transform.translate(
                    // chaque point est décalé dans le temps
                    offset: Offset(
                      0,
                      -5 *
                          max(0.0, sin((controller.value - i * 0.15) * 2 * pi)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: CircleAvatar(radius: 3.5, backgroundColor: color),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
