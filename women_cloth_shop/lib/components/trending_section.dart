import 'package:flutter/material.dart';

import '../models/product.dart';
import 'product_card.dart';

/// A row of products that scrolls sideways.
class TrendingSection extends StatelessWidget {
  final List<Product> products;

  /// Space before the first and after the last product.
  final double sidePadding;

  const TrendingSection({
    super.key,
    required this.products,
    this.sidePadding = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: sidePadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          for (final product in products)
            SizedBox(width: 170, child: ProductCardWidget(product: product)),
        ],
      ),
    );
  }
}
