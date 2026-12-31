import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../data/products_grid.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import 'product_card.dart';

const double _columnGap = 12;
const double _rowGap = 22;

/// Home page product grid, for use inside a [CustomScrollView].
class ProductSliverGrid extends StatelessWidget {
  const ProductSliverGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) => SliverMasonryGrid.count(
        crossAxisCount: productColumns(constraints.crossAxisExtent),
        mainAxisSpacing: _rowGap,
        crossAxisSpacing: _columnGap,
        childCount: ProductGridData.products.length,
        itemBuilder: (_, index) =>
            ProductCardWidget(product: ProductGridData.products[index]),
      ),
    );
  }
}

/// Scrolling product grid used by the category pages.
class ProductGrid extends StatelessWidget {
  final List<Product> products;

  const ProductGrid({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => MasonryGridView.count(
        crossAxisCount: productColumns(constraints.maxWidth),
        physics: const BouncingScrollPhysics(),
        // Lets the last row scroll clear of the bottom tab bar.
        padding: const EdgeInsets.only(bottom: 24),
        mainAxisSpacing: _rowGap,
        crossAxisSpacing: _columnGap,
        itemCount: products.length,
        itemBuilder: (_, index) => ProductCardWidget(product: products[index]),
      ),
    );
  }
}
