import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/shared_prefs_provider.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';

final wishlistProvider = NotifierProvider<WishlistNotifier, List<String>>(
  WishlistNotifier.new,
);

/// Wishlisted products, most recently added first.
final wishlistProductsProvider = Provider<List<Product>>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  return ref
      .watch(wishlistProvider)
      .map(repo.byId)
      .whereType<Product>()
      .toList();
});

final isWishlistedProvider = Provider.family<bool, String>(
  (ref, id) => ref.watch(wishlistProvider).contains(id),
);

class WishlistNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    return ref.read(sharedPrefsProvider).getStringList(PrefKeys.wishlist) ??
        const ['p03', 'p10', 'p12'];
  }

  /// Returns `true` when the product ends up wishlisted.
  bool toggle(String productId) {
    final added = !state.contains(productId);
    state = added
        ? [productId, ...state]
        : state.where((id) => id != productId).toList();
    _persist();
    return added;
  }

  void remove(String productId) {
    state = state.where((id) => id != productId).toList();
    _persist();
  }

  void clear() {
    state = const [];
    _persist();
  }

  void _persist() =>
      ref.read(sharedPrefsProvider).setStringList(PrefKeys.wishlist, state);
}
