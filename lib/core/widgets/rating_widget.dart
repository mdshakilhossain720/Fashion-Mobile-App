import 'package:flutter/material.dart';

import '../utils/context_ext.dart';
import '../utils/formatters.dart';

/// Compact "★ 4.8 (312)" rating.
class RatingWidget extends StatelessWidget {
  const RatingWidget({
    super.key,
    required this.rating,
    this.reviewCount,
    this.size = 13,
  });

  final double rating;
  final int? reviewCount;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: size + 2, color: c.star),
        const SizedBox(width: 3),
        Text(
          rating.toStringAsFixed(1),
          style: context.text.labelMedium?.copyWith(fontSize: size - 0.5),
        ),
        if (reviewCount != null) ...[
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              '(${formatCount(reviewCount!)})',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodySmall?.copyWith(fontSize: size - 1),
            ),
          ),
        ],
      ],
    );
  }
}

/// Five-star row supporting half stars.
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.size = 16});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final fill = rating - i;
        final icon = fill >= 1
            ? Icons.star_rounded
            : fill >= 0.5
                ? Icons.star_half_rounded
                : Icons.star_outline_rounded;
        return Icon(
          icon,
          size: size,
          color: fill > 0 ? c.star : c.border,
        );
      }),
    );
  }
}
