import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import '../../features/cart/cart_actions.dart';
import '../utils/context_ext.dart';
import 'app_network_image.dart';
import 'price_label.dart';
import 'rating_widget.dart';
import 'wishlist_button.dart';

/// Product tile used in grids and carousels.
///
/// Height is deterministic — image (4:5) plus [infoHeight] — so grids and
/// horizontal lists can size cells exactly and never overflow.
class ProductCard extends ConsumerStatefulWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.showSoldProgress = false,
  });

  final Product product;
  final bool showSoldProgress;

  static const imageAspect = 4 / 5;

  /// Height of the text area below the image for the current text scale.
  static double infoHeight(BuildContext context, {bool withProgress = false}) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return (104 + (withProgress ? 22 : 0)) * scale.clamp(1.0, 1.3);
  }

  static double heightFor(
    BuildContext context,
    double width, {
    bool withProgress = false,
  }) =>
      width / imageAspect + infoHeight(context, withProgress: withProgress);

  @override
  ConsumerState<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends ConsumerState<ProductCard> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final c = context.colors;
    final category = ref.read(productRepositoryProvider).category(p.category);

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      duration: AppDurations.fast,
      curve: Curves.easeOut,
      child: Material(
        color: c.surface,
        borderRadius: AppRadius.card,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(Routes.product(p.id)),
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: ProductCard.imageAspect,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppNetworkImage(p.imageUrl),
                    if (p.stock == 0)
                      ColoredBox(
                        color: Colors.black.withValues(alpha: 0.35),
                        child: Center(
                          child: Text(
                            'SOLD OUT',
                            style: context.text.labelSmall
                                ?.copyWith(color: Colors.white),
                          ),
                        ),
                      ),
                    Positioned(
                      top: AppSpacing.sm,
                      left: AppSpacing.sm,
                      child: ProductBadgeTag(product: p),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: WishlistButton(product: p),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  category.label.toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.labelSmall?.copyWith(
                                    color: c.textSecondary,
                                    fontSize: 9.5,
                                  ),
                                ),
                              ),
                              RatingWidget(rating: p.rating, size: 11.5),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall,
                          ),
                        ],
                      ),
                      if (widget.showSoldProgress) _SoldProgress(product: p),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: PriceLabel(
                              price: p.price,
                              originalPrice: p.originalPrice,
                              size: PriceSize.small,
                            ),
                          ),
                          _AddButton(
                            onTap: () =>
                                addToCartWithFeedback(context, ref, p),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: 'Add to cart',
      child: Material(
        color: c.inverse,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: 32,
            child: Icon(LucideIcons.plus, size: 17, color: c.onInverse),
          ),
        ),
      ),
    );
  }
}

class _SoldProgress extends StatelessWidget {
  const _SoldProgress({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: AppRadius.chip,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: product.soldPercent / 100),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 5,
                color: c.sale,
                backgroundColor: c.border,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '${product.soldPercent}% sold',
          style: context.text.bodySmall?.copyWith(fontSize: 10.5),
        ),
      ],
    );
  }
}
