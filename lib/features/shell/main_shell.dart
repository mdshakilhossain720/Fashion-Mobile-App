import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/custom_bottom_navigation.dart';
import '../cart/cart_provider.dart';
import '../wishlist/wishlist_provider.dart';
import 'navigation_provider.dart';

/// Hosts the five tab branches. [StatefulNavigationShell] keeps each
/// branch's navigator alive, so scroll position and state persist.
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = navigationShell.currentIndex;

    // Mirror router state into Riverpod (e.g. after context.go('/cart')).
    if (ref.read(navTabProvider).index != index) {
      Future.microtask(
        () => ref.read(navTabProvider.notifier).select(AppTab.values[index]),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: CustomBottomNavigation(
        currentIndex: index,
        wishlistCount: ref.watch(wishlistProvider).length,
        cartCount: ref.watch(cartCountProvider),
        onTap: (i) {
          ref.read(navTabProvider.notifier).select(AppTab.values[i]);
          // Re-tapping the active tab pops back to its root.
          navigationShell.goBranch(i, initialLocation: i == index);
        },
      ),
    );
  }
}
