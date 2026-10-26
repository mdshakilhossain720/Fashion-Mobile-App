import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/router/routes.dart';
import '../../core/utils/feedback.dart';
import '../../data/models/product.dart';
import '../wishlist/wishlist_provider.dart';
import 'cart_provider.dart';

/// Shared "add to bag" behaviour with snackbar feedback and a View action.
void addToCartWithFeedback(
  BuildContext context,
  WidgetRef ref,
  Product product, {
  int quantity = 1,
  String? size,
  String? colorName,
}) {
  if (product.stock == 0) {
    showAppSnack(context, '${product.name} is out of stock',
        icon: LucideIcons.circleAlert);
    return;
  }
  ref.read(cartProvider.notifier).add(
        product,
        quantity: quantity,
        size: size,
        colorName: colorName,
      );
  showAppSnack(
    context,
    'Added to bag · ${product.name}',
    icon: LucideIcons.shoppingBag,
    actionLabel: 'VIEW',
    onAction: () => context.go(Routes.cart),
  );
}

void toggleWishlistWithFeedback(
  BuildContext context,
  WidgetRef ref,
  Product product,
) {
  final added = ref.read(wishlistProvider.notifier).toggle(product.id);
  showAppSnack(
    context,
    added ? 'Saved to wishlist' : 'Removed from wishlist',
    icon: added ? LucideIcons.heart : LucideIcons.heartOff,
    actionLabel: added ? 'VIEW' : 'UNDO',
    onAction: added
        ? () => context.go(Routes.wishlist)
        : () => ref.read(wishlistProvider.notifier).toggle(product.id),
  );
}
