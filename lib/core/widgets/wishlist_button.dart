import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme/app_spacing.dart';
import '../../data/models/product.dart';
import '../../features/cart/cart_actions.dart';
import '../../features/wishlist/wishlist_provider.dart';
import '../utils/context_ext.dart';

/// Heart toggle with a springy scale animation.
class WishlistButton extends ConsumerWidget {
  const WishlistButton({
    super.key,
    required this.product,
    this.size = 34,
    this.background,
  });

  final Product product;
  final double size;
  final Color? background;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(isWishlistedProvider(product.id));
    final c = context.colors;

    return Semantics(
      button: true,
      label: active ? 'Remove from wishlist' : 'Add to wishlist',
      child: Material(
        color: background ?? c.surfaceElevated.withValues(alpha: 0.92),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => toggleWishlistWithFeedback(context, ref, product),
          child: SizedBox.square(
            dimension: size,
            child: AnimatedSwitcher(
              duration: AppDurations.medium,
              switchInCurve: Curves.elasticOut,
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                active ? Icons.favorite_rounded : LucideIcons.heart,
                key: ValueKey(active),
                size: size * 0.5,
                color: active ? c.sale : c.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
