import 'package:flutter/painting.dart';

import 'category.dart';

class ProductColor {
  const ProductColor(this.name, this.color);

  final String name;
  final Color color;
}

enum ProductBadge {
  sale('Sale'),
  newIn('New'),
  bestseller('Bestseller');

  const ProductBadge(this.label);
  final String label;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.type,
    required this.imageUrl,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.description,
    this.gallery = const [],
    this.originalPrice,
    this.availableSizes = const [],
    this.availableColors = const [],
    this.highlights = const [],
    this.isNew = false,
    this.isBestSeller = false,
    this.isFlashSale = false,
    this.isTrending = false,
    this.stock = 25,
    this.soldPercent = 0,
  });

  final String id;
  final String name;
  final CategoryId category;

  /// Sub-type used for collection chips, e.g. "Shirts".
  final String type;
  final String imageUrl;
  final List<String> gallery;
  final int price;
  final int? originalPrice;
  final double rating;
  final int reviewCount;
  final String description;
  final List<String> availableSizes;
  final List<ProductColor> availableColors;
  final List<String> highlights;
  final bool isNew;
  final bool isBestSeller;
  final bool isFlashSale;
  final bool isTrending;
  final int stock;

  /// Flash-sale progress shown as "Sold xx%".
  final int soldPercent;

  bool get isDiscounted => originalPrice != null && originalPrice! > price;

  int get discountPercentage =>
      isDiscounted ? ((1 - price / originalPrice!) * 100).round() : 0;

  List<String> get images => [imageUrl, ...gallery];

  ProductBadge? get badge {
    if (isDiscounted) return ProductBadge.sale;
    if (isNew) return ProductBadge.newIn;
    if (isBestSeller) return ProductBadge.bestseller;
    return null;
  }

  String get stockLabel {
    if (stock == 0) return 'Out of stock';
    if (stock <= 5) return 'Only $stock left';
    return 'In stock';
  }

  bool get isLowStock => stock > 0 && stock <= 5;
}
