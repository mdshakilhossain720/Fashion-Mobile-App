import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/price_label.dart';
import '../../../core/widgets/quantity_selector.dart';
import '../../../data/mock/mock_content.dart';
import '../../../data/models/cart_item.dart';
import '../../../data/models/product.dart';
import '../../wishlist/wishlist_provider.dart';
import '../cart_provider.dart';

/// Cart line with thumbnail, variant, price and quantity controls.
/// Pass `null` callbacks for a read-only variant (order review).
class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.item,
    this.onQuantityChanged,
    this.onRemove,
  });

  final CartItem item;
  final ValueChanged<int>? onQuantityChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final p = item.product;
    final c = context.colors;
    final editable = onQuantityChanged != null;

    return InkWell(
      onTap: () => context.push(Routes.product(p.id)),
      borderRadius: AppRadius.card,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: editable ? 88 : 64,
              height: editable ? 110 : 80,
              child: AppNetworkImage(
                p.imageUrl,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                compactFallback: true,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleSmall,
                        ),
                      ),
                      if (onRemove != null)
                        InkResponse(
                          onTap: onRemove,
                          radius: 18,
                          child: Padding(
                            padding: const EdgeInsets.only(left: AppSpacing.sm),
                            child: Icon(
                              LucideIcons.trash2,
                              size: 17,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (item.variantLabel.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(item.variantLabel, style: context.text.bodySmall),
                  ],
                  SizedBox(height: editable ? AppSpacing.md : 4),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formatBdt(item.lineTotal),
                              style: context.text.titleMedium,
                            ),
                            if (item.quantity > 1 || !editable)
                              Text(
                                '${item.quantity} × ${formatBdt(p.price)}',
                                style: context.text.bodySmall?.copyWith(
                                  fontSize: 11,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (editable)
                        QuantitySelector(
                          quantity: item.quantity,
                          compact: true,
                          onChanged: onQuantityChanged!,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bag card

/// Editable bag line: image, brand, variant, prices, quantity, wishlist and
/// remove. Removal plays a collapse animation before [onRemove] fires.
class CartItemCard extends ConsumerStatefulWidget {
  const CartItemCard({
    super.key,
    required this.item,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  final CartItem item;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  @override
  ConsumerState<CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends ConsumerState<CartItemCard>
    with SingleTickerProviderStateMixin {
  late final _exit = AnimationController(
    vsync: this,
    duration: AppDurations.medium,
    value: 1,
  );

  @override
  void dispose() {
    _exit.dispose();
    super.dispose();
  }

  Future<void> _remove() async {
    if (_exit.isAnimating) return;
    await _exit.reverse();
    if (mounted) widget.onRemove();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final p = item.product;
    final c = context.colors;
    final wishlisted = ref.watch(isWishlistedProvider(p.id));
    final color = p.availableColors
        .where((col) => col.name == item.colorName)
        .firstOrNull;

    final curved = CurvedAnimation(parent: _exit, curve: Curves.easeInOut);
    return SizeTransition(
      sizeFactor: curved,
      alignment: Alignment.topCenter,
      child: FadeTransition(
        opacity: curved,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Dismissible(
            key: ValueKey('dismiss-${item.key}'),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => widget.onRemove(),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: AppSpacing.xl),
              decoration: BoxDecoration(
                color: c.sale.withValues(alpha: 0.12),
                borderRadius: AppRadius.card,
              ),
              child: Icon(LucideIcons.trash2, color: c.sale),
            ),
            child: Material(
              color: c.surfaceElevated,
              borderRadius: AppRadius.card,
              child: InkWell(
                borderRadius: AppRadius.card,
                onTap: () => context.push(Routes.product(p.id)),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.card,
                    border: Border.all(color: c.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          SizedBox(
                            width: 92,
                            height: 118,
                            child: AppNetworkImage(
                              p.imageUrl,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              compactFallback: true,
                            ),
                          ),
                          if (p.isDiscounted)
                            Positioned(
                              top: 6,
                              left: 6,
                              child: DiscountBadge(
                                percent: p.discountPercentage,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'NOVA  ·  ${p.type.toUpperCase()}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.text.labelSmall
                                            ?.copyWith(
                                              color: c.accent,
                                              letterSpacing: 1.2,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        p.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.text.titleSmall,
                                      ),
                                    ],
                                  ),
                                ),
                                _MiniIcon(
                                  icon: wishlisted
                                      ? Icons.favorite
                                      : LucideIcons.heart,
                                  color: wishlisted ? c.sale : null,
                                  tooltip: wishlisted
                                      ? 'Remove from wishlist'
                                      : 'Save to wishlist',
                                  onTap: () {
                                    final added = ref
                                        .read(wishlistProvider.notifier)
                                        .toggle(p.id);
                                    showAppSnack(
                                      context,
                                      added
                                          ? 'Saved to wishlist'
                                          : 'Removed from wishlist',
                                      icon: LucideIcons.heart,
                                    );
                                  },
                                ),
                                _MiniIcon(
                                  icon: LucideIcons.trash2,
                                  tooltip: 'Remove',
                                  onTap: _remove,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: [
                                if (item.size != null)
                                  _VariantChip(label: 'Size ${item.size}'),
                                if (item.colorName != null)
                                  _VariantChip(
                                    label: item.colorName!,
                                    swatch: color?.color,
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            PriceLabel(
                              price: p.price,
                              originalPrice: p.originalPrice,
                              size: PriceSize.small,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                QuantitySelector(
                                  quantity: item.quantity,
                                  compact: true,
                                  max: p.stock.clamp(1, 10),
                                  onChanged: widget.onQuantityChanged,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    // Scales down on very narrow cards.
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: _LineSubtotal(item.lineTotal),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LineSubtotal extends StatelessWidget {
  const _LineSubtotal(this.amount);

  final int amount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'Subtotal',
          style: context.text.bodySmall?.copyWith(fontSize: 10.5),
        ),
        AnimatedSwitcher(
          duration: AppDurations.fast,
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: SizeTransition(
              sizeFactor: a,
              axis: Axis.horizontal,
              child: child,
            ),
          ),
          child: Text(
            formatBdt(amount),
            key: ValueKey(amount),
            style: context.text.titleSmall,
          ),
        ),
      ],
    );
  }
}

class _MiniIcon extends StatelessWidget {
  const _MiniIcon({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.color,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 18,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: AnimatedSwitcher(
            duration: AppDurations.fast,
            transitionBuilder: (child, a) =>
                ScaleTransition(scale: a, child: child),
            child: Icon(
              icon,
              key: ValueKey(icon),
              size: 17,
              color: color ?? context.colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _VariantChip extends StatelessWidget {
  const _VariantChip({required this.label, this.swatch});

  final String label;
  final Color? swatch;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: c.surface, borderRadius: AppRadius.chip),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (swatch != null) ...[
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: swatch,
                shape: BoxShape.circle,
                border: Border.all(color: c.border),
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(label, style: context.text.bodySmall?.copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Coupon

class CouponSection extends ConsumerStatefulWidget {
  const CouponSection({super.key});

  @override
  ConsumerState<CouponSection> createState() => _CouponSectionState();
}

class _CouponSectionState extends ConsumerState<CouponSection> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply([String? code]) {
    if (code != null) _controller.text = code;
    FocusScope.of(context).unfocus();
    final subtotal = ref.read(cartSummaryProvider).subtotal;
    final error = ref
        .read(couponProvider.notifier)
        .apply(_controller.text, subtotal);
    setState(() => _error = error);
    // Success is shown inline; a snackbar would cover the checkout bar.
    if (error == null) {
      HapticFeedback.lightImpact();
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final applied = ref.watch(couponProvider);
    final discount = ref.watch(cartSummaryProvider.select((s) => s.discount));

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: c.surface, borderRadius: AppRadius.card),
      child: AnimatedSize(
        duration: AppDurations.medium,
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: AppDurations.medium,
          child: applied != null
              ? _AppliedCoupon(
                  key: const ValueKey('applied'),
                  code: applied,
                  discount: discount,
                  onRemove: () => ref.read(couponProvider.notifier).remove(),
                )
              : Column(
                  key: const ValueKey('input'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.ticket, size: 18, color: c.accent),
                        const SizedBox(width: AppSpacing.sm),
                        Text('Have a coupon?', style: context.text.titleSmall),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            textCapitalization: TextCapitalization.characters,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _apply(),
                            onChanged: (_) {
                              if (_error != null) setState(() => _error = null);
                            },
                            decoration: InputDecoration(
                              hintText: 'Enter code, e.g. SAVE10',
                              fillColor: c.background,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: AppRadius.field,
                                borderSide: BorderSide(
                                  color: _error == null ? c.border : c.sale,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        SizedBox(
                          width: 92,
                          child: CustomPrimaryButton(
                            label: 'Apply',
                            height: 46,
                            onPressed: _apply,
                          ),
                        ),
                      ],
                    ),
                    AnimatedSize(
                      duration: AppDurations.fast,
                      child: _error == null
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.sm,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    LucideIcons.circleAlert,
                                    size: 14,
                                    color: c.sale,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      _error!,
                                      style: context.text.bodySmall?.copyWith(
                                        color: c.sale,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final code in mockCoupons.keys.take(3))
                          ActionChip(
                            label: Text(code),
                            avatar: Icon(
                              LucideIcons.tag,
                              size: 13,
                              color: c.textSecondary,
                            ),
                            onPressed: () => _apply(code),
                          ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _AppliedCoupon extends StatelessWidget {
  const _AppliedCoupon({
    super.key,
    required this.code,
    required this.discount,
    required this.onRemove,
  });

  final String code;
  final int discount;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: AppDurations.slow,
      curve: Curves.elasticOut,
      builder: (_, t, child) => Transform.scale(scale: t, child: child),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: c.success.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(LucideIcons.badgeCheck, color: c.success, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$code applied', style: context.text.titleSmall),
                Text(
                  discount > 0
                      ? 'You save ${formatBdt(discount)}'
                      : mockCoupons[code] ?? '',
                  style: context.text.bodySmall?.copyWith(
                    color: c.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          TextButton(onPressed: onRemove, child: const Text('Remove')),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Summary

/// Subtotal / shipping / discount / total block.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({
    super.key,
    required this.subtotal,
    required this.shipping,
    required this.discount,
    this.coupon,
    this.title = 'Order Summary',
    this.showTax = false,
    this.shippingLabel = 'Shipping',
  });

  factory OrderSummaryCard.fromSummary(
    CartSummary s, {
    String? title,
    bool showTax = true,
    String shippingLabel = 'Shipping',
  }) => OrderSummaryCard(
    subtotal: s.subtotal,
    shipping: s.shipping,
    discount: s.discount,
    coupon: s.coupon,
    title: title ?? 'Order Summary',
    showTax: showTax,
    shippingLabel: shippingLabel,
  );

  final int subtotal;
  final int shipping;
  final int discount;
  final String? coupon;
  final String title;

  /// Shows a VAT row; prices in this demo are VAT-inclusive.
  final bool showTax;
  final String shippingLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final total = (subtotal + shipping - discount).clamp(0, 1 << 31);

    Widget row(
      String label,
      String value, {
      Color? color,
      bool bold = false,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: bold
                  ? context.text.titleMedium
                  : context.text.bodyMedium?.copyWith(color: c.textSecondary),
            ),
          ),
          AnimatedSwitcher(
            duration: AppDurations.fast,
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).animate(a),
                child: child,
              ),
            ),
            child: Text(
              value,
              key: ValueKey(value),
              style: (bold ? context.text.titleLarge : context.text.titleSmall)
                  ?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: c.surface, borderRadius: AppRadius.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          row('Subtotal', formatBdt(subtotal)),
          AnimatedSize(
            duration: AppDurations.fast,
            child: discount > 0
                ? row(
                    coupon == null ? 'Discount' : 'Discount ($coupon)',
                    '−${formatBdt(discount)}',
                    color: c.success,
                  )
                : const SizedBox(width: double.infinity),
          ),
          row(
            shippingLabel,
            shipping == 0 ? 'Free' : formatBdt(shipping),
            color: shipping == 0 ? c.success : null,
          ),
          if (showTax) row('VAT', 'Included'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Divider(),
          ),
          row('Total', formatBdt(total), bold: true),
        ],
      ),
    );
  }
}

/// Free-delivery progress hint shown above the bag items.
class FreeShippingBanner extends StatelessWidget {
  const FreeShippingBanner({super.key, required this.summary});

  final CartSummary summary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final remaining = summary.remainingForFreeShipping;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.accent.withValues(alpha: 0.12),
        borderRadius: AppRadius.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.truck, size: 17, color: c.textPrimary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  remaining == 0
                      ? 'You unlocked free standard delivery'
                      : 'Add ${formatBdt(remaining)} more for free delivery',
                  style: context.text.labelMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TweenAnimationBuilder<double>(
            tween: Tween(end: summary.freeShippingProgress),
            duration: AppDurations.slow,
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => ClipRRect(
              borderRadius: AppRadius.chip,
              child: LinearProgressIndicator(
                value: v,
                minHeight: 5,
                color: c.accent,
                backgroundColor: c.border,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sticky bottom bar with the payable amount and a primary action.
class TotalActionBar extends StatelessWidget {
  const TotalActionBar({
    super.key,
    required this.total,
    required this.label,
    required this.onPressed,
    this.caption = 'Total',
    this.icon = LucideIcons.arrowRight,
    this.loading = false,
  });

  final int total;
  final String label;
  final String caption;
  final IconData icon;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.background,
        border: Border(top: BorderSide(color: c.border)),
        boxShadow: [
          BoxShadow(
            color: c.shadow,
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        AppSpacing.md,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(caption, style: context.text.bodySmall),
                AnimatedSwitcher(
                  duration: AppDurations.fast,
                  child: Text(
                    formatBdt(total),
                    key: ValueKey(total),
                    style: context.text.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: CustomPrimaryButton(
                label: label,
                icon: icon,
                loading: loading,
                onPressed: onPressed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Added-to-bag confirmation

Future<void> showAddedToBagSheet(
  BuildContext context, {
  required Product product,
  required int quantity,
  String? size,
  String? colorName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    builder: (sheetContext) => _AddedToBagSheet(
      product: product,
      quantity: quantity,
      variant: [if (size != null) 'Size $size', ?colorName].join('  ·  '),
    ),
  );
}

class _AddedToBagSheet extends ConsumerWidget {
  const _AddedToBagSheet({
    required this.product,
    required this.quantity,
    required this.variant,
  });

  final Product product;
  final int quantity;
  final String variant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final count = ref.watch(cartCountProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: AppDurations.slow,
                  curve: Curves.elasticOut,
                  builder: (_, t, child) =>
                      Transform.scale(scale: t, child: child),
                  child: Icon(
                    LucideIcons.circleCheck,
                    color: c.success,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Added to your bag',
                    style: context.text.titleMedium,
                  ),
                ),
                Text(
                  '$count ${count == 1 ? 'item' : 'items'} in bag',
                  style: context.text.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                SizedBox(
                  width: 72,
                  height: 90,
                  child: AppNetworkImage(
                    product.imageUrl,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    compactFallback: true,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                      if (variant.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(variant, style: context.text.bodySmall),
                      ],
                      const SizedBox(height: 2),
                      Text('Qty $quantity', style: context.text.bodySmall),
                      const SizedBox(height: AppSpacing.xs),
                      PriceLabel(
                        price: product.price * quantity,
                        originalPrice: product.originalPrice == null
                            ? null
                            : product.originalPrice! * quantity,
                        size: PriceSize.small,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: CustomPrimaryButton(
                    label: 'Keep Shopping',
                    variant: ButtonVariant.outlined,
                    height: 48,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: CustomPrimaryButton(
                    label: 'View Bag',
                    icon: LucideIcons.shoppingBag,
                    height: 48,
                    onPressed: () {
                      final router = GoRouter.of(context);
                      Navigator.of(context).pop();
                      router.go(Routes.cart);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
