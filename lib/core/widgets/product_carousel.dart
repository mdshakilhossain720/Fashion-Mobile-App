import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app/theme/app_spacing.dart';
import '../../data/models/product.dart';
import 'product_card.dart';
import 'section_header.dart';

/// Horizontal product list with an optional section header.
class ProductCarousel extends StatelessWidget {
  const ProductCarousel({
    super.key,
    required this.products,
    this.title,
    this.subtitle,
    this.onViewAll,
    this.showSoldProgress = false,
    this.headerTrailing,
  });

  final List<Product> products;
  final String? title;
  final String? subtitle;
  final VoidCallback? onViewAll;
  final bool showSoldProgress;
  final Widget? headerTrailing;

  @override
  Widget build(BuildContext context) {
    // Responsive card width, capped for tablets.
    final cardWidth = 160.w.clamp(150.0, 210.0);
    final height = ProductCard.heightFor(
      context,
      cardWidth,
      withProgress: showSoldProgress,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null) ...[
          SectionHeader(
            title: title!,
            subtitle: subtitle,
            onViewAll: onViewAll,
            trailing: headerTrailing,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.pagePadding,
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (_, i) => SizedBox(
              width: cardWidth,
              child: ProductCard(
                product: products[i],
                showSoldProgress: showSoldProgress,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
