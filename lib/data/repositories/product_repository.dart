import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../mock/mock_categories.dart';
import '../mock/mock_products.dart';
import '../models/category.dart';
import '../models/product.dart';

enum SortOption {
  featured('Featured'),
  newest('Newest'),
  priceLowHigh('Price: Low to High'),
  priceHighLow('Price: High to Low'),
  rating('Top Rated');

  const SortOption(this.label);
  final String label;
}

/// Preset product sections reachable from "View All".
enum ProductSection {
  all('Shop All'),
  flashSale('Flash Sale'),
  newArrivals('New Arrivals'),
  bestSellers('Best Sellers'),
  trending('Trending Now'),
  popular('Popular Products');

  const ProductSection(this.title);
  final String title;
}

class ProductFilter {
  const ProductFilter({
    this.query = '',
    this.categories = const {},
    this.types = const {},
    this.sizes = const {},
    this.colors = const {},
    this.minPrice = 0,
    this.maxPrice = maxPriceBound,
    this.minRating = 0,
    this.sort = SortOption.featured,
  });

  static const int maxPriceBound = 5000;

  final String query;
  final Set<CategoryId> categories;
  final Set<String> types;
  final Set<String> sizes;
  final Set<String> colors;
  final int minPrice;
  final int maxPrice;
  final double minRating;
  final SortOption sort;

  bool get hasPriceFilter => minPrice > 0 || maxPrice < maxPriceBound;

  /// Count of sheet-level filters (excludes search, chips and sort).
  int get activeSheetFilters =>
      (hasPriceFilter ? 1 : 0) +
      sizes.length +
      colors.length +
      (minRating > 0 ? 1 : 0);

  ProductFilter copyWith({
    String? query,
    Set<CategoryId>? categories,
    Set<String>? types,
    Set<String>? sizes,
    Set<String>? colors,
    int? minPrice,
    int? maxPrice,
    double? minRating,
    SortOption? sort,
  }) {
    return ProductFilter(
      query: query ?? this.query,
      categories: categories ?? this.categories,
      types: types ?? this.types,
      sizes: sizes ?? this.sizes,
      colors: colors ?? this.colors,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minRating: minRating ?? this.minRating,
      sort: sort ?? this.sort,
    );
  }
}

final productRepositoryProvider = Provider((ref) => const ProductRepository());

/// Read-only access to local demo data. No network or database.
class ProductRepository {
  const ProductRepository();

  List<Product> get all => mockProducts;
  List<Category> get categories => mockCategories;

  Product? byId(String id) {
    for (final p in mockProducts) {
      if (p.id == id) return p;
    }
    return null;
  }

  Category category(CategoryId id) =>
      mockCategories.firstWhere((c) => c.id == id);

  Category? categoryBySlug(String slug) {
    for (final c in mockCategories) {
      if (c.slug == slug) return c;
    }
    return null;
  }

  List<Product> byCategory(CategoryId id) =>
      mockProducts.where((p) => p.category == id).toList();

  List<Product> section(ProductSection section) => switch (section) {
        ProductSection.all => mockProducts,
        ProductSection.flashSale =>
          mockProducts.where((p) => p.isFlashSale).toList(),
        ProductSection.newArrivals =>
          mockProducts.where((p) => p.isNew).toList(),
        ProductSection.bestSellers =>
          mockProducts.where((p) => p.isBestSeller).toList(),
        ProductSection.trending =>
          mockProducts.where((p) => p.isTrending).toList(),
        ProductSection.popular => [...mockProducts]
          ..sort((a, b) => b.reviewCount.compareTo(a.reviewCount)),
      };

  List<Product> related(Product product, {int limit = 6}) {
    final same = mockProducts
        .where((p) => p.category == product.category && p.id != product.id);
    final others = mockProducts
        .where((p) => p.category != product.category && p.isTrending);
    return [...same, ...others].take(limit).toList();
  }

  List<Product> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return mockProducts.where((p) => _matches(p, q)).toList();
  }

  /// Pure filtering + sorting used by every listing screen.
  List<Product> apply(List<Product> source, ProductFilter f) {
    final q = f.query.trim().toLowerCase();
    final result = source.where((p) {
      if (q.isNotEmpty && !_matches(p, q)) return false;
      if (f.categories.isNotEmpty && !f.categories.contains(p.category)) {
        return false;
      }
      if (f.types.isNotEmpty && !f.types.contains(p.type)) return false;
      if (p.price < f.minPrice || p.price > f.maxPrice) return false;
      if (p.rating < f.minRating) return false;
      if (f.sizes.isNotEmpty &&
          !p.availableSizes.any((s) => f.sizes.contains(s))) {
        return false;
      }
      if (f.colors.isNotEmpty &&
          !p.availableColors.any((c) => f.colors.contains(c.name))) {
        return false;
      }
      return true;
    }).toList();

    switch (f.sort) {
      case SortOption.featured:
        break;
      case SortOption.newest:
        result.sort((a, b) => (b.isNew ? 1 : 0).compareTo(a.isNew ? 1 : 0));
      case SortOption.priceLowHigh:
        result.sort((a, b) => a.price.compareTo(b.price));
      case SortOption.priceHighLow:
        result.sort((a, b) => b.price.compareTo(a.price));
      case SortOption.rating:
        result.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return result;
  }

  bool _matches(Product p, String q) {
    final cat = category(p.category);
    return p.name.toLowerCase().contains(q) ||
        p.type.toLowerCase().contains(q) ||
        cat.name.toLowerCase().contains(q) ||
        cat.label.toLowerCase().contains(q);
  }
}
