import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../../data/models/product.dart';
import 'product_card.dart';

/// Responsive product grid as a sliver: 2 columns on phones, more on
/// wider screens, with cell heights matched to [ProductCard].
class SliverProductGrid extends StatelessWidget {
  const SliverProductGrid({
    super.key,
    required this.products,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.page),
  });

  final List<Product> products;
  final EdgeInsets padding;

  static const _spacing = AppSpacing.md;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: padding,
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.crossAxisExtent;
          final columns = width >= 900 ? 4 : (width >= 600 ? 3 : 2);
          final itemWidth = (width - _spacing * (columns - 1)) / columns;
          return SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: _spacing,
              mainAxisSpacing: AppSpacing.lg,
              mainAxisExtent: ProductCard.heightFor(context, itemWidth),
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) => _FadeIn(
                key: ValueKey(products[i].id),
                index: i,
                child: ProductCard(product: products[i]),
              ),
              childCount: products.length,
            ),
          );
        },
      ),
    );
  }
}

/// Box (non-sliver) wrapper for use inside regular scroll views.
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      slivers: [SliverProductGrid(products: products)],
    );
  }
}

/// Staggered fade/slide-in for grid items.
class _FadeIn extends StatelessWidget {
  const _FadeIn({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + (index % 6) * 60),
      curve: Curves.easeOutCubic,
      builder: (_, t, c) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 18 * (1 - t)), child: c),
      ),
      child: child,
    );
  }
}
