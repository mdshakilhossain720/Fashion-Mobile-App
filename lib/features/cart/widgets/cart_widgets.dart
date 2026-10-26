import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/quantity_selector.dart';
import '../../../data/models/cart_item.dart';
import '../cart_provider.dart';

/// Cart line with thumbnail, variant, price and quantity controls.
/// Pass `null` callbacks for a read-only variant (order details).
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
                                style: context.text.bodySmall
                                    ?.copyWith(fontSize: 11),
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

/// Subtotal / shipping / discount / total block.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({
    super.key,
    required this.subtotal,
    required this.shipping,
    required this.discount,
    this.coupon,
    this.title = 'Order Summary',
  });

  factory OrderSummaryCard.fromSummary(CartSummary s, {String? title}) =>
      OrderSummaryCard(
        subtotal: s.subtotal,
        shipping: s.shipping,
        discount: s.discount,
        coupon: s.coupon,
        title: title ?? 'Order Summary',
      );

  final int subtotal;
  final int shipping;
  final int discount;
  final String? coupon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final total = subtotal + shipping - discount;

    Widget row(String label, String value, {Color? color, bool bold = false}) =>
        Padding(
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
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          row('Subtotal', formatBdt(subtotal)),
          row(
            'Shipping',
            shipping == 0 ? 'Free' : formatBdt(shipping),
            color: shipping == 0 ? c.success : null,
          ),
          if (discount > 0)
            row(
              coupon == null ? 'Discount' : 'Discount ($coupon)',
              '−${formatBdt(discount)}',
              color: c.success,
            ),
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
