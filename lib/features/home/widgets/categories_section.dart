import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/category_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/repositories/product_repository.dart';

/// Two-row horizontally scrolling grid of category cards.
class CategoriesSection extends ConsumerWidget {
  const CategoriesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(productRepositoryProvider);
    final cardWidth = 112.w.clamp(104.0, 150.0);
    final cardHeight = cardWidth * 1.08;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Shop by Category',
          onViewAll: () => context.go(Routes.categories),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: cardHeight * 2 + AppSpacing.md,
          child: GridView.builder(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.pagePadding,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              mainAxisExtent: cardWidth,
            ),
            itemCount: repo.categories.length,
            itemBuilder: (_, i) {
              final cat = repo.categories[i];
              return CategoryCard(
                category: cat,
                itemCount: repo.byCategory(cat.id).length,
              );
            },
          ),
        ),
      ],
    );
  }
}
