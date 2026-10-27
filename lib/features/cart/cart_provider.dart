import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers/shared_prefs_provider.dart';
import '../../data/mock/mock_content.dart';
import '../../data/models/cart_item.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(
  CartNotifier.new,
);

final cartCountProvider = Provider<int>(
  (ref) => ref.watch(cartProvider).fold(0, (sum, i) => sum + i.quantity),
);

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() {
    final raw = ref.read(sharedPrefsProvider).getString(PrefKeys.cart);
    if (raw == null) return const [];
    final repo = ref.read(productRepositoryProvider);
    try {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      return [
        for (final m in list)
          if (repo.byId(m['productId'] as String) case final product?)
            CartItem(
              product: product,
              quantity: m['quantity'] as int,
              size: m['size'] as String?,
              colorName: m['color'] as String?,
            ),
      ];
    } catch (_) {
      return const [];
    }
  }

  /// Adds [product], merging with an existing line of the same variant.
  void add(
    Product product, {
    int quantity = 1,
    String? size,
    String? colorName,
  }) {
    final item = CartItem(
      product: product,
      quantity: quantity,
      size:
          size ??
          (product.availableSizes.isEmpty
              ? null
              : product.availableSizes.first),
      colorName:
          colorName ??
          (product.availableColors.isEmpty
              ? null
              : product.availableColors.first.name),
    );
    final index = state.indexWhere((i) => i.key == item.key);
    if (index == -1) {
      state = [...state, item];
    } else {
      final merged = state[index].copyWith(
        quantity: (state[index].quantity + quantity).clamp(1, 10),
      );
      state = [...state]..[index] = merged;
    }
    _persist();
  }

  void setQuantity(String key, int quantity) {
    if (quantity < 1) return remove(key);
    state = [
      for (final i in state)
        if (i.key == key) i.copyWith(quantity: quantity.clamp(1, 10)) else i,
    ];
    _persist();
  }

  void increment(String key) {
    final item = state.firstWhere((i) => i.key == key);
    setQuantity(key, item.quantity + 1);
  }

  void decrement(String key) {
    final item = state.firstWhere((i) => i.key == key);
    setQuantity(key, item.quantity - 1);
  }

  void remove(String key) {
    state = state.where((i) => i.key != key).toList();
    _persist();
  }

  /// Re-inserts a removed line (used by "Undo").
  void restore(CartItem item, int index) {
    final next = [...state];
    next.insert(index.clamp(0, next.length), item);
    state = next;
    _persist();
  }

  void clear() {
    state = const [];
    _persist();
  }

  void _persist() => ref
      .read(sharedPrefsProvider)
      .setString(
        PrefKeys.cart,
        jsonEncode(state.map((i) => i.toJson()).toList()),
      );
}

// ---------------------------------------------------------------------------
// Coupon

final couponProvider = NotifierProvider<CouponNotifier, String?>(
  CouponNotifier.new,
);

class CouponNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  /// Returns an error message, or `null` when the code was applied.
  String? apply(String code, int subtotal) {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return 'Enter a coupon code';
    if (!mockCoupons.containsKey(normalized)) {
      return 'This code is not valid. Try SAVE10';
    }
    if (normalized == 'WELCOME200' && subtotal < 1500) {
      return 'Spend ৳1,500 or more to use WELCOME200';
    }
    state = normalized;
    return null;
  }

  void remove() => state = null;
}

// ---------------------------------------------------------------------------
// Totals

class CartSummary {
  const CartSummary({
    required this.subtotal,
    required this.shipping,
    required this.discount,
    required this.itemCount,
    this.coupon,
  });

  final int subtotal;
  final int shipping;
  final int discount;
  final int itemCount;
  final String? coupon;

  int get total => (subtotal + shipping - discount).clamp(0, 1 << 31);

  int get remainingForFreeShipping =>
      (AppConstants.freeShippingThreshold - subtotal).clamp(0, 1 << 31);

  double get freeShippingProgress =>
      (subtotal / AppConstants.freeShippingThreshold).clamp(0.0, 1.0);
}

/// Computes totals for a given delivery fee (checkout varies it).
CartSummary computeSummary(
  List<CartItem> items,
  String? coupon, {
  int? deliveryFee,
}) {
  final subtotal = items.fold(0, (sum, i) => sum + i.lineTotal);
  final count = items.fold(0, (sum, i) => sum + i.quantity);

  var shipping = deliveryFee ?? AppConstants.standardShipping;
  final qualifiesFree =
      subtotal >= AppConstants.freeShippingThreshold &&
      shipping <= AppConstants.standardShipping;
  if (subtotal == 0 || qualifiesFree || coupon == 'FREESHIP') shipping = 0;

  final discount = switch (coupon) {
    'SAVE10' || 'NOVA10' => (subtotal * 0.10).round(),
    'WELCOME200' => subtotal >= 1500 ? 200 : 0,
    _ => 0,
  };

  return CartSummary(
    subtotal: subtotal,
    shipping: shipping,
    discount: discount,
    itemCount: count,
    coupon: coupon,
  );
}

final cartSummaryProvider = Provider<CartSummary>(
  (ref) => computeSummary(ref.watch(cartProvider), ref.watch(couponProvider)),
);
