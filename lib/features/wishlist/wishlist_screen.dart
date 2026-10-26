import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/feedback.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../core/widgets/product_grid.dart';
import '../cart/cart_provider.dart';
import 'wishlist_provider.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(wishlistProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wishlist'),
        actions: [
          if (products.isNotEmpty)
            PopupMenuButton<String>(
              tooltip: 'More',
              icon: const Icon(LucideIcons.ellipsisVertical, size: 20),
              onSelected: (v) {
                if (v == 'all') {
                  final cart = ref.read(cartProvider.notifier);
                  final inStock = products.where((p) => p.stock > 0).toList();
                  for (final p in inStock) {
                    cart.add(p);
                  }
                  showAppSnack(
                    context,
                    '${inStock.length} items moved to your bag',
                    icon: LucideIcons.shoppingBag,
                    actionLabel: 'VIEW',
                    onAction: () => context.go(Routes.cart),
                  );
                } else {
                  final saved = ref.read(wishlistProvider);
                  ref.read(wishlistProvider.notifier).clear();
                  showAppSnack(
                    context,
                    'Wishlist cleared',
                    icon: LucideIcons.trash2,
                    actionLabel: 'UNDO',
                    onAction: () {
                      for (final id in saved.reversed) {
                        ref.read(wishlistProvider.notifier).toggle(id);
                      }
                    },
                  );
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'all', child: Text('Add all to bag')),
                PopupMenuItem(value: 'clear', child: Text('Clear wishlist')),
              ],
            ),
        ],
      ),
      body: products.isEmpty
          ? EmptyStateWidget(
              icon: LucideIcons.heart,
              title: 'Your wishlist is empty',
              message:
                  'Tap the heart on anything you love and it will wait for you here.',
              actionLabel: 'Discover Products',
              onAction: () => context.go(Routes.home),
            )
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    AppSpacing.sm,
                    AppSpacing.page,
                    AppSpacing.lg,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      '${products.length} saved item${products.length == 1 ? '' : 's'}',
                      style: context.text.bodySmall,
                    ),
                  ),
                ),
                SliverProductGrid(products: products),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.xxl),
                ),
              ],
            ),
    );
  }
}
