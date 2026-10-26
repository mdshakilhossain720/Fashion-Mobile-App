import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../data/models/product.dart';
import '../utils/context_ext.dart';
import '../utils/formatters.dart';

/// Current price with optional struck-through original price.
class PriceLabel extends StatelessWidget {
  const PriceLabel({
    super.key,
    required this.price,
    this.originalPrice,
    this.size = PriceSize.medium,
  });

  final int price;
  final int? originalPrice;
  final PriceSize size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final discounted = originalPrice != null && originalPrice! > price;
    final (main, sub) = switch (size) {
      PriceSize.small => (14.0, 11.5),
      PriceSize.medium => (15.5, 12.5),
      PriceSize.large => (24.0, 15.0),
    };

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: AppSpacing.xs + 2,
      children: [
        Text(
          formatBdt(price),
          style: context.text.titleMedium?.copyWith(
            fontSize: main,
            fontWeight: FontWeight.w700,
            color: discounted ? c.sale : c.textPrimary,
            height: 1.1,
          ),
        ),
        if (discounted)
          Padding(
            padding: const EdgeInsets.only(bottom: 1),
            child: Text(
              formatBdt(originalPrice!),
              style: context.text.bodySmall?.copyWith(
                fontSize: sub,
                decoration: TextDecoration.lineThrough,
                decorationColor: c.textSecondary,
                height: 1.1,
              ),
            ),
          ),
      ],
    );
  }
}

enum PriceSize { small, medium, large }

/// "-20%" pill.
class DiscountBadge extends StatelessWidget {
  const DiscountBadge({super.key, required this.percent, this.large = false});

  final int percent;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 10 : 7,
        vertical: large ? 5 : 3,
      ),
      decoration: BoxDecoration(
        color: context.colors.sale,
        borderRadius: AppRadius.chip,
      ),
      child: Text(
        '-$percent%',
        style: context.text.labelSmall?.copyWith(
          color: Colors.white,
          letterSpacing: 0.2,
          fontSize: large ? 12 : 10.5,
        ),
      ),
    );
  }
}

/// Sale / New / Bestseller tag shown on product imagery.
class ProductBadgeTag extends StatelessWidget {
  const ProductBadgeTag({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final badge = product.badge;
    if (badge == null) return const SizedBox.shrink();
    if (badge == ProductBadge.sale) {
      return DiscountBadge(percent: product.discountPercentage);
    }
    final isNew = badge == ProductBadge.newIn;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isNew ? context.colors.inverse : AppColors.accent,
        borderRadius: AppRadius.chip,
      ),
      child: Text(
        badge.label.toUpperCase(),
        style: context.text.labelSmall?.copyWith(
          fontSize: 9.5,
          color: isNew ? context.colors.onInverse : AppColors.primary,
        ),
      ),
    );
  }
}
