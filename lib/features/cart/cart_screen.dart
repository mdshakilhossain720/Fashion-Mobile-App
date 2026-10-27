import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/feedback.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../profile/widgets/profile_widgets.dart';
import 'cart_provider.dart';
import 'widgets/cart_widgets.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final ok = await confirmAction(
      context,
      title: 'Clear your bag?',
      message: 'All items will be removed from your bag.',
      confirmLabel: 'Clear',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final notifier = ref.read(cartProvider.notifier);
    final previous = ref.read(cartProvider);
    notifier.clear();
    ref.read(couponProvider.notifier).remove();
    showAppSnack(
      context,
      'Bag cleared',
      icon: LucideIcons.trash2,
      actionLabel: 'UNDO',
      onAction: () {
        for (final (i, item) in previous.indexed) {
          notifier.restore(item, i);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final summary = ref.watch(cartSummaryProvider);
    final notifier = ref.read(cartProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(LucideIcons.arrowLeft, size: 22),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.home),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('My Bag'),
            AnimatedSwitcher(
              duration: AppDurations.fast,
              child: Text(
                summary.itemCount == 1
                    ? '1 item'
                    : '${summary.itemCount} items',
                key: ValueKey(summary.itemCount),
                style: context.text.bodySmall,
              ),
            ),
          ],
        ),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              tooltip: 'Clear bag',
              icon: const Icon(LucideIcons.trash2, size: 20),
              onPressed: () => _clear(context, ref),
            ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      bottomNavigationBar: AnimatedSwitcher(
        duration: AppDurations.medium,
        transitionBuilder: (child, a) =>
            SizeTransition(sizeFactor: a, child: child),
        child: items.isEmpty
            ? const SizedBox.shrink()
            : TotalActionBar(
                total: summary.total,
                label: 'Proceed to Checkout',
                onPressed: () => context.push(Routes.checkout),
              ),
      ),
      body: AnimatedSwitcher(
        duration: AppDurations.medium,
        child: items.isEmpty
            ? EmptyStateWidget(
                key: const ValueKey('empty'),
                icon: LucideIcons.shoppingBag,
                title: 'Your bag is waiting',
                message: "Discover something you'll love.",
                actionLabel: 'Start Shopping',
                onAction: () => context.push(Routes.shop),
              )
            : Center(
                key: const ValueKey('list'),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.sm,
                      AppSpacing.page,
                      AppSpacing.xl,
                    ),
                    children: [
                      FreeShippingBanner(summary: summary),
                      const SizedBox(height: AppSpacing.lg),
                      for (final (i, item) in items.indexed)
                        CartItemCard(
                          key: ValueKey(item.key),
                          item: item,
                          onQuantityChanged: (q) =>
                              notifier.setQuantity(item.key, q),
                          onRemove: () {
                            notifier.remove(item.key);
                            showAppSnack(
                              context,
                              'Removed · ${item.product.name}',
                              icon: LucideIcons.trash2,
                              actionLabel: 'UNDO',
                              onAction: () => notifier.restore(item, i),
                            );
                          },
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      const CouponSection(),
                      const SizedBox(height: AppSpacing.lg),
                      OrderSummaryCard.fromSummary(
                        summary,
                        shippingLabel: 'Estimated shipping',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Icon(
                            LucideIcons.info,
                            size: 14,
                            color: context.colors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Demo store · prices and fees are sample values.',
                              style: context.text.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
