import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_theme.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/custom_search_bar.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../core/widgets/product_grid.dart';
import '../../data/models/category.dart';
import '../../data/repositories/product_repository.dart';
import '../cart/cart_provider.dart';
import 'providers/product_listing_provider.dart';
import 'widgets/filter_bottom_sheet.dart';

/// Shared listing for Shop All, "View All" sections and every collection
/// (Men, Women, Kids, Sport, Home, Travel, Saree, Pants & Shirts, Attar).
class ProductListingScreen extends ConsumerStatefulWidget {
  const ProductListingScreen({super.key, required this.scope});

  final ListingScope scope;

  @override
  ConsumerState<ProductListingScreen> createState() =>
      _ProductListingScreenState();
}

class _ProductListingScreenState extends ConsumerState<ProductListingScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = widget.scope;
    final repo = ref.watch(productRepositoryProvider);
    final filter = ref.watch(productFilterProvider(scope));
    final notifier = ref.read(productFilterProvider(scope).notifier);
    final results = ref.watch(filteredProductsProvider(scope));
    final page = ref.watch(listingPageProvider(scope));
    final visible = results.take(page.visible).toList();
    final category = scope.category == null
        ? null
        : repo.category(scope.category!);
    final title = category?.name ?? scope.section!.title;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          if (category != null)
            _CollectionAppBar(
              category: category,
              count: repo.byCategory(category.id).length,
            )
          else
            SliverAppBar(
              pinned: true,
              title: Text(title),
              actions: const [_CartAction()],
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.lg,
                AppSpacing.page,
                AppSpacing.md,
              ),
              child: CustomSearchBar(
                controller: _search,
                hint: 'Search in $title',
                onChanged: notifier.setQuery,
                onClear: () {
                  _search.clear();
                  notifier.setQuery('');
                },
              ),
            ),
          ),
          SliverToBoxAdapter(child: _ChipsRow(scope: scope)),
          SliverPersistentHeader(
            pinned: true,
            delegate: _ToolbarDelegate(
              child: _Toolbar(scope: scope, count: results.length),
            ),
          ),
          if (filter.activeSheetFilters > 0)
            SliverToBoxAdapter(child: _ActiveFilters(scope: scope)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
          if (results.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateWidget(
                icon: LucideIcons.searchX,
                title: 'No products found',
                message: 'Try a different search or loosen your filters to see more.',
                actionLabel: 'Clear Filters',
                onAction: () {
                  _search.clear();
                  notifier.clearAll();
                },
              ),
            )
          else ...[
            SliverProductGrid(products: visible),
            SliverToBoxAdapter(
              child: _LoadMore(
                shown: visible.length,
                total: results.length,
                loading: page.loading,
                onTap: ref.read(listingPageProvider(scope).notifier).loadMore,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CollectionAppBar extends StatelessWidget {
  const _CollectionAppBar({required this.category, required this.count});

  final Category category;
  final int count;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;
    return SliverAppBar(
      pinned: true,
      stretch: true,
      expandedHeight: 230,
      backgroundColor: context.colors.background,
      leading: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: CircleIconButton(
          icon: LucideIcons.arrowLeft,
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      actions: const [_CartAction(onImage: true)],
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          // Switch icon/title colour once the image collapses.
          final collapsed =
              constraints.maxHeight <= kToolbarHeight + topPad + 20;
          return FlexibleSpaceBar(
            stretchModes: const [StretchMode.zoomBackground],
            titlePadding: const EdgeInsetsDirectional.only(
              start: 56,
              bottom: 14,
              end: 56,
            ),
            centerTitle: collapsed,
            title: AnimatedDefaultTextStyle(
              duration: AppDurations.fast,
              style: context.text.titleMedium!.copyWith(
                color: collapsed ? context.colors.textPrimary : Colors.white,
              ),
              child: Text(category.name, maxLines: 1),
            ),
            background: Stack(
              fit: StackFit.expand,
              children: [
                AppNetworkImage(category.imageUrl),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x66000000),
                        Color(0x0D000000),
                        Color(0xB3000000),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpacing.page,
                  right: AppSpacing.page,
                  bottom: 44,
                  child: Text(
                    '${category.tagline}  ·  $count pieces',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CartAction extends ConsumerWidget {
  const _CartAction({this.onImage = false});

  final bool onImage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(cartCountProvider);
    final icon = Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: onImage
          ? CircleIconButton(
              icon: LucideIcons.shoppingBag,
              tooltip: 'Cart',
              onPressed: () => context.go(Routes.cart),
            )
          : const Icon(LucideIcons.shoppingBag, size: 21),
    );
    if (onImage) {
      return Padding(
        padding: const EdgeInsets.only(right: AppSpacing.md),
        child: Center(child: icon),
      );
    }
    return IconButton(
      tooltip: 'Cart',
      onPressed: () => context.go(Routes.cart),
      icon: icon,
    );
  }
}

/// Category chips (Shop All) or product-type chips (collections).
class _ChipsRow extends ConsumerWidget {
  const _ChipsRow({required this.scope});

  final ListingScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(productFilterProvider(scope));
    final notifier = ref.read(productFilterProvider(scope).notifier);
    final repo = ref.watch(productRepositoryProvider);
    final source = ref.watch(scopeProductsProvider(scope));

    final List<(String, bool, VoidCallback)> chips;
    if (scope.isCollection) {
      final types = <String>{for (final p in source) p.type}.toList();
      if (types.length < 2) return const SizedBox.shrink();
      chips = [
        ('All', filter.types.isEmpty, () => notifier.selectType(null)),
        for (final t in types)
          (t, filter.types.contains(t), () => notifier.selectType(t)),
      ];
    } else {
      final present = <CategoryId>{for (final p in source) p.category};
      chips = [
        ('All', filter.categories.isEmpty, () => notifier.selectCategory(null)),
        for (final c in repo.categories.where((c) => present.contains(c.id)))
          (
            c.label,
            filter.categories.contains(c.id),
            () => notifier.selectCategory(c.id),
          ),
      ];
    }

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.pagePadding,
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, i) {
          final (label, selected, onTap) = chips[i];
          return ChoiceChip(
            label: Text(label),
            selected: selected,
            onSelected: (_) => onTap(),
            labelStyle: context.text.labelMedium?.copyWith(
              color: selected
                  ? context.colors.onInverse
                  : context.colors.textPrimary,
            ),
          );
        },
      ),
    );
  }
}

class _Toolbar extends ConsumerWidget {
  const _Toolbar({required this.scope, required this.count});

  final ListingScope scope;
  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final filter = ref.watch(productFilterProvider(scope));
    final notifier = ref.read(productFilterProvider(scope).notifier);

    return Container(
      color: c.background,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Row(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: AppDurations.fast,
              child: Text(
                '$count item${count == 1 ? '' : 's'}',
                key: ValueKey(count),
                style: context.text.bodySmall,
              ),
            ),
          ),
          PopupMenuButton<SortOption>(
            tooltip: 'Sort',
            initialValue: filter.sort,
            onSelected: notifier.setSort,
            itemBuilder: (_) => [
              for (final s in SortOption.values)
                CheckedPopupMenuItem(
                  value: s,
                  checked: s == filter.sort,
                  child: Text(s.label),
                ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.arrowUpDown, size: 16),
                  const SizedBox(width: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: Text(
                      filter.sort.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Badge(
            isLabelVisible: filter.activeSheetFilters > 0,
            label: Text('${filter.activeSheetFilters}'),
            child: OutlinedButton.icon(
              onPressed: () => showFilterBottomSheet(context, scope),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                side: BorderSide(color: c.border),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.chip),
              ),
              icon: const Icon(LucideIcons.slidersHorizontal, size: 15),
              label: Text('Filter', style: context.text.labelMedium),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolbarDelegate extends SliverPersistentHeaderDelegate {
  _ToolbarDelegate({required this.child});

  final Widget child;

  @override
  double get minExtent => 56;
  @override
  double get maxExtent => 56;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      SizedBox.expand(child: child);

  @override
  bool shouldRebuild(_ToolbarDelegate old) => old.child != child;
}

/// Removable chips for applied sheet filters + Clear all.
class _ActiveFilters extends ConsumerWidget {
  const _ActiveFilters({required this.scope});

  final ListingScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(productFilterProvider(scope));
    final n = ref.read(productFilterProvider(scope).notifier);

    final chips = <(String, VoidCallback)>[
      if (f.hasPriceFilter)
        ('${formatBdt(f.minPrice)}–${formatBdt(f.maxPrice)}', n.clearPrice),
      for (final s in f.sizes) ('Size $s', () => n.removeSize(s)),
      for (final c in f.colors) (c, () => n.removeColor(c)),
      if (f.minRating > 0) ('★ ${f.minRating}+', n.clearRating),
    ];

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.pagePadding,
        children: [
          for (final (label, onRemove) in chips)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: InputChip(
                label: Text(label),
                onDeleted: onRemove,
                deleteIcon: const Icon(LucideIcons.x, size: 14),
              ),
            ),
          TextButton(
            onPressed: n.clearAll,
            child: Text(
              'Clear Filters',
              style: context.text.labelMedium?.copyWith(
                color: context.colors.sale,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadMore extends StatelessWidget {
  const _LoadMore({
    required this.shown,
    required this.total,
    required this.loading,
    required this.onTap,
  });

  final int shown;
  final int total;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final done = shown >= total;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.xl,
        AppSpacing.page,
        AppSpacing.xxxl,
      ),
      child: Column(
        children: [
          Text('Showing $shown of $total', style: context.text.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: 160,
            child: ClipRRect(
              borderRadius: AppRadius.chip,
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : shown / total,
                minHeight: 3,
                color: c.textPrimary,
                backgroundColor: c.border,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (done)
            Text(
              "You've seen it all ✦",
              style: AppTheme.display(context.text.titleMedium),
            )
          else
            SizedBox(
              width: 200,
              child: OutlinedButton(
                onPressed: loading ? null : onTap,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(borderRadius: AppRadius.chip),
                ),
                child: loading
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Load More'),
              ),
            ),
        ],
      ),
    );
  }
}
