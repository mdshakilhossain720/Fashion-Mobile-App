import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../core/widgets/selectors.dart';
import '../../data/models/order.dart';
import 'orders_provider.dart';
import 'widgets/order_card.dart';

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(orderStatusFilterProvider);
    final orders = ref.watch(filteredOrdersProvider);
    final hasAny = ref.watch(ordersProvider).isNotEmpty;
    final filter = ref.read(orderStatusFilterProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: !hasAny
          ? EmptyStateWidget(
              icon: LucideIcons.package,
              title: 'No orders yet',
              message: 'When you place an order it will show up here.',
              actionLabel: 'Start Shopping',
              onAction: () => context.go(Routes.home),
            )
          : Column(
              children: [
                SizedBox(
                  height: 54,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.page,
                      vertical: AppSpacing.sm,
                    ),
                    children: [
                      SelectChip(
                        label: 'All',
                        selected: status == null,
                        onTap: () => filter.select(null),
                      ),
                      for (final s in OrderStatus.values)
                        Padding(
                          padding: const EdgeInsets.only(left: AppSpacing.sm),
                          child: SelectChip(
                            label: s.label,
                            selected: status == s,
                            onTap: () => filter.select(s),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: orders.isEmpty
                      ? EmptyStateWidget(
                          icon: LucideIcons.packageSearch,
                          title: 'No ${status?.label.toLowerCase()} orders',
                          message: 'Try another filter to see more orders.',
                          actionLabel: 'Show All',
                          onAction: () => filter.select(null),
                        )
                      : Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.page,
                                AppSpacing.sm,
                                AppSpacing.page,
                                AppSpacing.xxl,
                              ),
                              itemCount: orders.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: AppSpacing.md),
                              itemBuilder: (_, i) => OrderCard(
                                order: orders[i],
                                onTap: () =>
                                    context.push(Routes.order(orders[i].id)),
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}
