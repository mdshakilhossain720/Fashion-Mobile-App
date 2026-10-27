import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_network_image.dart';
import '../../data/models/order.dart';
import '../cart/widgets/cart_widgets.dart';
import '../profile/widgets/profile_widgets.dart';
import '../shell/not_found_screen.dart';
import 'orders_provider.dart';
import 'widgets/order_card.dart';

class OrderDetailsScreen extends ConsumerWidget {
  const OrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderByIdProvider(orderId));
    if (order == null) return NotFoundScreen(path: 'order $orderId');
    final c = context.colors;

    return Scaffold(
      appBar: AppBar(title: Text('Order ${order.id}')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              AppSpacing.xxl,
            ),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Placed ${formatDateTime(order.placedAt)}',
                      style: context.text.bodySmall,
                    ),
                  ),
                  OrderStatusBadge(order.status),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              ProfileSection(
                title: 'Track Order',
                child: order.status == OrderStatus.cancelled
                    ? Row(
                        children: [
                          Icon(LucideIcons.circleX, color: c.sale, size: 20),
                          const SizedBox(width: AppSpacing.md),
                          const Expanded(
                            child: Text(
                              'This order was cancelled. Any payment made '
                              'will be refunded to the original method.',
                            ),
                          ),
                        ],
                      )
                    : _TrackingTimeline(order: order),
              ),
              const SizedBox(height: AppSpacing.xl),
              ProfileSection(
                title: 'Items (${order.itemCount})',
                padded: false,
                child: Column(
                  children: [
                    for (final item in order.items)
                      ListTile(
                        onTap: () =>
                            context.push(Routes.product(item.product.id)),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.xs,
                        ),
                        leading: SizedBox.square(
                          dimension: 52,
                          child: AppNetworkImage(
                            item.product.imageUrl,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                            compactFallback: true,
                          ),
                        ),
                        title: Text(
                          item.product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleSmall,
                        ),
                        subtitle: Text(
                          [
                            if (item.variantLabel.isNotEmpty) item.variantLabel,
                            'Qty ${item.quantity}',
                          ].join('  ·  '),
                        ),
                        trailing: Text(
                          formatBdt(item.lineTotal),
                          style: context.text.titleSmall,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ProfileSection(
                title: 'Delivery',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(
                      icon: LucideIcons.mapPin,
                      title: order.address.fullName,
                      lines: [order.address.singleLine, order.address.phone],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _InfoRow(
                      icon: LucideIcons.truck,
                      title: order.delivery.title,
                      lines: [
                        if (order.status == OrderStatus.delivered)
                          'Delivered'
                        else if (order.status != OrderStatus.cancelled)
                          'Estimated by ${formatDate(order.estimatedDelivery)}'
                        else
                          order.delivery.eta,
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _InfoRow(
                      icon: LucideIcons.creditCard,
                      title: order.payment.title,
                      lines: [order.payment.subtitle],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              OrderSummaryCard(
                subtotal: order.subtotal,
                shipping: order.shipping,
                discount: order.discount,
                title: 'Payment Summary',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.lines,
  });

  final IconData icon;
  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: context.colors.textSecondary),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.titleSmall),
              for (final l in lines)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xxs),
                  child: Text(l, style: context.text.bodySmall),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Vertical stepper over [Order.trackingSteps].
class _TrackingTimeline extends StatelessWidget {
  const _TrackingTimeline({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const steps = Order.trackingSteps;

    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 24,
                  child: Column(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i <= order.trackingStep
                              ? c.success
                              : Colors.transparent,
                          border: Border.all(
                            color: i <= order.trackingStep
                                ? c.success
                                : c.border,
                            width: 2,
                          ),
                        ),
                        child: i <= order.trackingStep
                            ? const Icon(
                                LucideIcons.check,
                                size: 12,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            color: i < order.trackingStep
                                ? c.success
                                : c.border,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < steps.length - 1 ? AppSpacing.lg : 0,
                    ),
                    child: Text(
                      steps[i],
                      style: context.text.bodyMedium?.copyWith(
                        color: i <= order.trackingStep
                            ? c.textPrimary
                            : c.textSecondary,
                        fontWeight: i == order.trackingStep
                            ? FontWeight.w700
                            : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
