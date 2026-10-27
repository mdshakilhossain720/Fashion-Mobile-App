import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../data/models/category.dart';
import '../utils/context_ext.dart';
import 'app_network_image.dart';

/// Image-led category tile with a label over a soft bottom scrim.
class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.category,
    this.itemCount,
    this.large = false,
  });

  final Category category;
  final int? itemCount;

  /// Larger typography + tagline for the Categories screen.
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: AppRadius.card,
      clipBehavior: Clip.antiAlias,
      color: context.colors.surface,
      child: InkWell(
        onTap: () => context.push(Routes.collection(category.id)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(category.imageUrl),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.45, 1],
                  colors: [Colors.transparent, Color(0xB3000000)],
                ),
              ),
            ),
            Positioned(
              left: large ? AppSpacing.lg : AppSpacing.sm + 2,
              right: large ? AppSpacing.lg : AppSpacing.sm,
              bottom: large ? AppSpacing.lg : AppSpacing.sm + 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    large ? category.name : category.label,
                    maxLines: large ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style:
                        (large
                                ? context.text.titleLarge
                                : context.text.titleSmall)
                            ?.copyWith(color: Colors.white, height: 1.15),
                  ),
                  if (large) ...[
                    const SizedBox(height: 2),
                    Text(
                      category.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                  if (itemCount != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      '$itemCount items',
                      style: context.text.bodySmall?.copyWith(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
