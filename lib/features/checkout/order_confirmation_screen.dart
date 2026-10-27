import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/buttons.dart';
import '../cart/widgets/cart_widgets.dart';
import '../orders/orders_provider.dart';
import '../shell/not_found_screen.dart';
import 'widgets/checkout_widgets.dart';

/// Shown after a demo order is "placed". No real order or payment exists.
class OrderConfirmationScreen extends ConsumerWidget {
  const OrderConfirmationScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderByIdProvider(orderId));
    if (order == null) return NotFoundScreen(path: 'order $orderId');
    final c = context.colors;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(Routes.home);
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.xxl,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                children: [
                  const Center(child: _SuccessBadge()),
                  const SizedBox(height: AppSpacing.xl),
                  _FadeUp(
                    delay: 250,
                    child: Column(
                      children: [
                        Text(
                          'Demo Order Placed Successfully',
                          textAlign: TextAlign.center,
                          style: context.text.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Thanks for trying the NOVA checkout. This was a '
                          'demo — no real order was created and no payment '
                          'was taken.',
                          textAlign: TextAlign.center,
                          style: context.text.bodyMedium?.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _FadeUp(
                    delay: 400,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: AppRadius.card,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'SAMPLE ORDER REFERENCE',
                            style: context.text.labelSmall?.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: SelectableText(
                                  order.id,
                                  style: context.text.titleLarge?.copyWith(
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Copy reference',
                                icon: const Icon(LucideIcons.copy, size: 16),
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(text: order.id),
                                  );
                                  showAppSnack(
                                    context,
                                    'Reference copied',
                                    icon: LucideIcons.copy,
                                  );
                                },
                              ),
                            ],
                          ),
                          const Divider(height: AppSpacing.xl),
                          _InfoRow(
                            icon: LucideIcons.package,
                            label: 'Items',
                            value: '${order.itemCount}',
                          ),
                          _InfoRow(
                            icon: LucideIcons.truck,
                            label: order.delivery.title,
                            value:
                                'Est. ${formatDate(order.estimatedDelivery)}',
                          ),
                          _InfoRow(
                            icon: paymentStyle(context, order.payment).$1,
                            label: 'Payment',
                            value: order.payment.title,
                          ),
                          _InfoRow(
                            icon: LucideIcons.mapPin,
                            label: 'Deliver to',
                            value: order.address.fullName,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _FadeUp(
                    delay: 500,
                    child: OrderSummaryCard(
                      subtotal: order.subtotal,
                      shipping: order.shipping,
                      discount: order.discount,
                      showTax: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _FadeUp(
                    delay: 600,
                    child: Column(
                      children: [
                        CustomPrimaryButton(
                          label: 'Continue Shopping',
                          icon: LucideIcons.shoppingBag,
                          onPressed: () => context.go(Routes.home),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        CustomPrimaryButton(
                          label: 'View Demo Order',
                          variant: ButtonVariant.outlined,
                          onPressed: () => context.go(Routes.order(order.id)),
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
    );
  }
}

/// Check mark that pops in inside an expanding ring.
class _SuccessBadge extends StatelessWidget {
  const _SuccessBadge();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      builder: (context, t, _) {
        final ring = Curves.easeOutCubic.transform(t);
        final pop = Curves.elasticOut.transform(
          ((t - 0.25) / 0.75).clamp(0.0, 1.0),
        );
        return SizedBox.square(
          dimension: 120,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 120 * ring,
                height: 120 * ring,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.success.withValues(alpha: 0.12 * ring),
                ),
              ),
              Transform.scale(
                scale: pop,
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: c.success,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    LucideIcons.check,
                    color: Colors.white,
                    size: 38,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FadeUp extends StatelessWidget {
  const _FadeUp({required this.child, required this.delay});

  final Widget child;

  /// Start offset in milliseconds within a shared timeline.
  final int delay;

  @override
  Widget build(BuildContext context) {
    final total = delay + 400;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      child: child,
      builder: (_, t, child) {
        final v = Curves.easeOutCubic.transform(
          ((t * total - delay) / 400).clamp(0.0, 1.0),
        );
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - v)),
            child: child,
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 16, color: context.colors.accent),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(label, style: context.text.bodyMedium)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
