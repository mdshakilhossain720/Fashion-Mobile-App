import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../data/models/order.dart';

/// Coloured pill showing an order's status.
class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge(this.status, {super.key});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.14),
        borderRadius: AppRadius.chip,
      ),
      child: Text(
        status.label,
        style: context.text.labelSmall?.copyWith(
          color: status.color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Summary row for an order: id, date, thumbnails, total and status.
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  static const _maxThumbs = 3;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final extra = order.items.length - _maxThumbs;

    return Material(
      color: c.surface,
      borderRadius: AppRadius.card,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order ${order.id}',
                          style: context.text.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          formatDate(order.placedAt),
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  OrderStatusBadge(order.status),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  for (final item in order.items.take(_maxThumbs))
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: SizedBox.square(
                        dimension: 52,
                        child: AppNetworkImage(
                          item.product.imageUrl,
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                          compactFallback: true,
                        ),
                      ),
                    ),
                  if (extra > 0)
                    Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.background,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: Text('+$extra', style: context.text.labelMedium),
                    ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatBdt(order.total),
                        style: context.text.titleMedium,
                      ),
                      Text(
                        '${order.itemCount} item${order.itemCount == 1 ? '' : 's'}',
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(
                    LucideIcons.creditCard,
                    size: 14,
                    color: c.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      order.payment.title,
                      style: context.text.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    'View details',
                    style: context.text.labelMedium?.copyWith(color: c.accent),
                  ),
                  Icon(LucideIcons.chevronRight, size: 16, color: c.accent),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
