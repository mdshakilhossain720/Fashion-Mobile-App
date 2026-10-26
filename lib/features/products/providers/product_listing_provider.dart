import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/category.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';

/// Identifies a listing: either a preset section or a category collection.
/// Used as the family key so every listing keeps independent filters.
class ListingScope {
  const ListingScope.section(ProductSection this.section) : category = null;
  const ListingScope.category(CategoryId this.category) : section = null;

  final ProductSection? section;
  final CategoryId? category;

  bool get isCollection => category != null;

  @override
  bool operator ==(Object other) =>
      other is ListingScope &&
      other.section == section &&
      other.category == category;

  @override
  int get hashCode => Object.hash(section, category);
}

/// Products before user filters are applied.
final scopeProductsProvider = Provider.family<List<Product>, ListingScope>(
  (ref, scope) {
    final repo = ref.watch(productRepositoryProvider);
    return scope.category != null
        ? repo.byCategory(scope.category!)
        : repo.section(scope.section!);
  },
);

final productFilterProvider = NotifierProvider.autoDispose
    .family<ProductFilterNotifier, ProductFilter, ListingScope>(
  ProductFilterNotifier.new,
);

class ProductFilterNotifier extends Notifier<ProductFilter> {
  ProductFilterNotifier(this.scope);

  final ListingScope scope;

  @override
  ProductFilter build() => const ProductFilter();

  void setQuery(String q) => state = state.copyWith(query: q);
  void setSort(SortOption s) => state = state.copyWith(sort: s);

  /// Single-select chip: `null` means "All".
  void selectCategory(CategoryId? id) =>
      state = state.copyWith(categories: id == null ? {} : {id});

  void selectType(String? type) =>
      state = state.copyWith(types: type == null ? {} : {type});

  /// Replaces sheet-level filters (price, size, colour, rating).
  void applySheet(ProductFilter draft) => state = state.copyWith(
        minPrice: draft.minPrice,
        maxPrice: draft.maxPrice,
        sizes: draft.sizes,
        colors: draft.colors,
        minRating: draft.minRating,
      );

  void removeSize(String s) =>
      state = state.copyWith(sizes: {...state.sizes}..remove(s));

  void removeColor(String c) =>
      state = state.copyWith(colors: {...state.colors}..remove(c));

  void clearPrice() => state = state.copyWith(
        minPrice: 0,
        maxPrice: ProductFilter.maxPriceBound,
      );

  void clearRating() => state = state.copyWith(minRating: 0);

  void clearAll() => state = ProductFilter(sort: state.sort);
}

final filteredProductsProvider =
    Provider.autoDispose.family<List<Product>, ListingScope>((ref, scope) {
  final repo = ref.watch(productRepositoryProvider);
  final source = ref.watch(scopeProductsProvider(scope));
  final filter = ref.watch(productFilterProvider(scope));
  return repo.apply(source, filter);
});

// ---------------------------------------------------------------------------
// Pagination ("Load more" demo)

class PageState {
  const PageState({required this.visible, this.loading = false});
  final int visible;
  final bool loading;
}

final listingPageProvider = NotifierProvider.autoDispose
    .family<ListingPageNotifier, PageState, ListingScope>(
  ListingPageNotifier.new,
);

class ListingPageNotifier extends Notifier<PageState> {
  ListingPageNotifier(this.scope);

  final ListingScope scope;

  @override
  PageState build() {
    // Reset paging whenever filters change.
    ref.watch(productFilterProvider(scope));
    return const PageState(visible: AppConstants.productsPerPage);
  }

  Future<void> loadMore() async {
    if (state.loading) return;
    state = PageState(visible: state.visible, loading: true);
    // Simulated latency so the loading state is visible.
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!ref.mounted) return;
    state = PageState(visible: state.visible + AppConstants.productsPerPage);
  }
}
