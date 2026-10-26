import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/widgets/product_carousel.dart';
import '../../core/widgets/product_grid.dart';
import '../../core/widgets/section_header.dart';
import '../../data/repositories/product_repository.dart';
import 'widgets/app_header.dart';
import 'widgets/categories_section.dart';
import 'widgets/editorial_sections.dart';
import 'widgets/flash_sale_section.dart';
import 'widgets/hero_carousel.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(productRepositoryProvider);
    final popular = repo.section(ProductSection.popular).take(6).toList();

    const gap = SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl));
    Widget box(Widget child) => SliverToBoxAdapter(child: child);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: Theme.of(context).colorScheme.primary,
          // Demo pull-to-refresh: nothing to fetch, just a short pause.
          onRefresh: () => Future.delayed(const Duration(milliseconds: 800)),
          child: CustomScrollView(
            slivers: [
              box(const AppHeader()),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
              box(const HeroCarousel()),
              gap,
              box(const FlashSaleSection()),
              gap,
              box(const CategoriesSection()),
              gap,
              box(
                SectionHeader(
                  title: 'Popular Products',
                  subtitle: 'Most-loved by NOVA shoppers',
                  onViewAll: () =>
                      context.push(Routes.section(ProductSection.popular)),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
              SliverProductGrid(products: popular),
              gap,
              box(
                ProductCarousel(
                  title: 'New Arrivals',
                  subtitle: 'Just landed this week',
                  products: repo.section(ProductSection.newArrivals),
                  onViewAll: () =>
                      context.push(Routes.section(ProductSection.newArrivals)),
                ),
              ),
              gap,
              box(const PromoBanner()),
              gap,
              box(
                ProductCarousel(
                  title: 'Best Sellers',
                  subtitle: 'Wardrobe favourites, restocked',
                  products: repo.section(ProductSection.bestSellers),
                  onViewAll: () =>
                      context.push(Routes.section(ProductSection.bestSellers)),
                ),
              ),
              gap,
              box(const TrendingCollectionsSection()),
              gap,
              box(const ReviewsSection()),
              gap,
              box(const JournalSection()),
              gap,
              //box(const HomeFooter()),
            ],
          ),
        ),
      ),
    );
  }
}
