import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Variant selection on the product details screen.
class ProductSelection {
  const ProductSelection({
    this.imageIndex = 0,
    this.size,
    this.colorName,
    this.quantity = 1,
    this.showSizeError = false,
  });

  final int imageIndex;
  final String? size;
  final String? colorName;
  final int quantity;
  final bool showSizeError;

  ProductSelection copyWith({
    int? imageIndex,
    String? size,
    String? colorName,
    int? quantity,
    bool? showSizeError,
  }) {
    return ProductSelection(
      imageIndex: imageIndex ?? this.imageIndex,
      size: size ?? this.size,
      colorName: colorName ?? this.colorName,
      quantity: quantity ?? this.quantity,
      showSizeError: showSizeError ?? this.showSizeError,
    );
  }
}

final productSelectionProvider = NotifierProvider.autoDispose
    .family<ProductSelectionNotifier, ProductSelection, String>(
      ProductSelectionNotifier.new,
    );

class ProductSelectionNotifier extends Notifier<ProductSelection> {
  ProductSelectionNotifier(this.productId);

  final String productId;

  @override
  ProductSelection build() => const ProductSelection();

  void selectImage(int i) => state = state.copyWith(imageIndex: i);

  void selectSize(String s) =>
      state = state.copyWith(size: s, showSizeError: false);

  void selectColor(String c) => state = state.copyWith(colorName: c);

  void setQuantity(int q) => state = state.copyWith(quantity: q.clamp(1, 10));

  void flagMissingSize() => state = state.copyWith(showSizeError: true);
}
