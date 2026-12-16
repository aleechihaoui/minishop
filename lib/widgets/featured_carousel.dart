import 'package:flutter/material.dart';

import '../models/product.dart';
import 'featured_card.dart';

// Carrousel : la carte du centre est plus grande que les autres
class FeaturedCarousel extends StatefulWidget {
  final List<Product> products;

  const FeaturedCarousel({super.key, required this.products});

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel> {
  final controller = PageController(viewportFraction: 0.58, initialPage: 1);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 320,
      child: PageView.builder(
        controller: controller,
        itemCount: widget.products.length,
        itemBuilder: (context, i) => AnimatedBuilder(
          animation: controller,
          child: Center(
            child: FeaturedCard(
              product: widget.products[i],
              heroPrefix: 'coeur',
            ),
          ),
          builder: (context, child) {
            final page = controller.position.haveDimensions
                ? controller.page!
                : controller.initialPage.toDouble();
            // plus la carte est loin du centre, plus elle est petite
            final ecart = (page - i).abs().clamp(0.0, 1.0);
            return Transform.scale(scale: 1 - 0.18 * ecart, child: child);
          },
        ),
      ),
    );
  }
}
