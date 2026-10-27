import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/feedback.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../data/models/address.dart';
import '../../data/models/order.dart';
import '../cart/cart_provider.dart';
import '../cart/widgets/cart_widgets.dart';
import '../profile/address_provider.dart';
import '../profile/widgets/address_form_sheet.dart';
import '../profile/widgets/profile_widgets.dart';
import 'checkout_provider.dart';
import 'widgets/checkout_widgets.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  /// Direction of the last step change, for the slide transition.
  bool _forward = true;

  /// Set once the demo order is submitted so the emptied cart doesn't
  /// flash the empty state before navigation.
  bool _submitted = false;

  void _back() {
    if (!ref.read(checkoutProvider.notifier).back()) {
      context.canPop() ? context.pop() : context.go(Routes.cart);
    }
  }

  Future<void> _primary() async {
    final notifier = ref.read(checkoutProvider.notifier);
    final step = ref.read(checkoutProvider).step;
    if (step != CheckoutStep.review) {
      final error = notifier.next();
      if (error != null) {
        showAppSnack(context, error, icon: LucideIcons.mapPin);
      }
      return;
    }

    setState(() => _submitted = true);
    final id = await notifier.placeOrder();
    if (!mounted) return;
    if (id == null) {
      setState(() => _submitted = false);
      showAppSnack(
        context,
        'Please review your delivery details',
        icon: LucideIcons.circleAlert,
      );
      return;
    }
    context.go(Routes.orderSuccess(id));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(checkoutProvider.select((s) => s.step), (prev, next) {
      _forward = prev == null || next.index > prev.index;
    });

    final state = ref.watch(checkoutProvider);
    final summary = ref.watch(checkoutSummaryProvider);
    final items = ref.watch(cartProvider);

    if (items.isEmpty && !_submitted) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: EmptyStateWidget(
          icon: LucideIcons.shoppingBag,
          title: 'Your bag is waiting',
          message: "Discover something you'll love.",
          actionLabel: 'Start Shopping',
          onAction: () => context.go(Routes.shop),
        ),
      );
    }

    final label = switch (state.step) {
      CheckoutStep.address => 'Continue to Shipping',
      CheckoutStep.shipping => 'Continue to Payment',
      CheckoutStep.payment => 'Review Order',
      CheckoutStep.review => 'Place Demo Order',
    };

    final body = switch (state.step) {
      CheckoutStep.address => const _AddressStep(),
      CheckoutStep.shipping => const _ShippingStep(),
      CheckoutStep.payment => const _PaymentStep(),
      CheckoutStep.review => const _ReviewStep(),
    };

    return PopScope(
      canPop: state.step == CheckoutStep.address && !state.placing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !state.placing) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Checkout'),
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(LucideIcons.arrowLeft, size: 22),
            onPressed: state.placing ? null : _back,
          ),
        ),
        bottomNavigationBar: TotalActionBar(
          total: summary.total,
          caption: 'Total payable',
          label: label,
          icon: state.step == CheckoutStep.review
              ? LucideIcons.lock
              : LucideIcons.arrowRight,
          loading: state.placing,
          onPressed: _primary,
        ),
        body: Stack(
          children: [
            Column(
              children: [
                CheckoutProgress(
                  step: state.step,
                  onStepTap: state.placing
                      ? null
                      : ref.read(checkoutProvider.notifier).goTo,
                ),
                const Divider(),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: AppDurations.medium,
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      final incoming = child.key == ValueKey(state.step);
                      final dx = (_forward == incoming) ? 0.08 : -0.08;
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween(
                            begin: Offset(dx, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey(state.step),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: ListView(
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.page,
                              AppSpacing.lg,
                              AppSpacing.page,
                              AppSpacing.xl,
                            ),
                            children: [body],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            IgnorePointer(
              ignoring: !state.placing,
              child: AnimatedOpacity(
                opacity: state.placing ? 1 : 0,
                duration: AppDurations.medium,
                child: const _PlacingOverlay(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlacingOverlay extends StatelessWidget {
  const _PlacingOverlay();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ColoredBox(
      color: c.background.withValues(alpha: 0.85),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 44,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: c.accent,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Placing your demo order…', style: context.text.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Nothing is sent to a server or charged',
              style: context.text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader(this.title, this.subtitle);

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.text.headlineSmall),
          const SizedBox(height: 4),
          Text(subtitle, style: context.text.bodySmall),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 1 · Address

class _AddressStep extends ConsumerWidget {
  const _AddressStep();

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final saved = await showAddressForm(context);
    if (saved != null) {
      ref.read(checkoutProvider.notifier).selectAddress(saved.id);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    SavedAddress address,
    int index,
  ) async {
    final ok = await confirmAction(
      context,
      title: 'Delete address?',
      message: '${address.label.title} · ${address.singleLine}',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final notifier = ref.read(addressesProvider.notifier)..remove(address.id);
    showAppSnack(
      context,
      'Address deleted',
      icon: LucideIcons.trash2,
      actionLabel: 'UNDO',
      onAction: () => notifier.restore(address, index),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses = ref.watch(addressesProvider);
    final selected = ref.watch(checkoutAddressProvider);
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _StepHeader(
          'Delivery Address',
          'Where should we send your order?',
        ),
        if (addresses.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: AppRadius.card,
            ),
            child: Column(
              children: [
                Icon(LucideIcons.mapPinPlus, size: 30, color: c.accent),
                const SizedBox(height: AppSpacing.md),
                Text('No saved addresses yet', style: context.text.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Add a delivery address to continue.',
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall,
                ),
              ],
            ),
          )
        else
          for (final (i, a) in addresses.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AddressCard(
                key: ValueKey(a.id),
                address: a,
                selected: a.id == selected?.id,
                onSelect: () =>
                    ref.read(checkoutProvider.notifier).selectAddress(a.id),
                onEdit: () => showAddressForm(context, existing: a),
                onDelete: () => _delete(context, ref, a, i),
              ),
            ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: () => _add(context, ref),
          icon: const Icon(LucideIcons.plus, size: 18),
          label: const Text('Add New Address'),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: c.border, width: 1.2),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Step 2 · Shipping

class _ShippingStep extends ConsumerWidget {
  const _ShippingStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final delivery = ref.watch(checkoutProvider.select((s) => s.delivery));
    final items = ref.watch(cartProvider);
    final coupon = ref.watch(couponProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _StepHeader('Shipping Method', 'Choose how fast you want it.'),
        for (final option in checkoutDeliveryOptions)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: ShippingOptionCard(
              option: option,
              fee: computeSummary(
                items,
                coupon,
                deliveryFee: option.fee,
              ).shipping,
              selected: delivery == option,
              onTap: () =>
                  ref.read(checkoutProvider.notifier).setDelivery(option),
            ),
          ),
        const NoticeBanner(
          message:
              'Delivery fees and dates are sample values for this '
              'demo, not real shipping quotes.',
        ),
        const SizedBox(height: AppSpacing.xl),
        OrderSummaryCard.fromSummary(ref.watch(checkoutSummaryProvider)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Step 3 · Payment

class _PaymentStep extends ConsumerWidget {
  const _PaymentStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payment = ref.watch(checkoutProvider.select((s) => s.payment));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _StepHeader(
          'Payment Method',
          'Select how you would like to pay.',
        ),
        for (final m in PaymentMethod.values)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: PaymentOptionCard(
              method: m,
              selected: payment == m,
              onTap: () => ref.read(checkoutProvider.notifier).setPayment(m),
            ),
          ),
        AnimatedSwitcher(
          duration: AppDurations.medium,
          child: payment == PaymentMethod.cod
              ? const NoticeBanner(
                  key: ValueKey('cod'),
                  icon: LucideIcons.banknote,
                  message:
                      'Demo checkout: nothing is charged and no order '
                      'is sent to a store.',
                )
              : NoticeBanner(
                  key: const ValueKey('online'),
                  icon: LucideIcons.shieldCheck,
                  message:
                      'Demo only. ${payment.title} will not open and no '
                      'payment is taken. This app never asks for card '
                      'numbers, PINs or OTPs.',
                ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Step 4 · Review

class _ReviewStep extends ConsumerWidget {
  const _ReviewStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(checkoutProvider);
    final notifier = ref.read(checkoutProvider.notifier);
    final items = ref.watch(cartProvider);
    final address = ref.watch(checkoutAddressProvider);
    final summary = ref.watch(checkoutSummaryProvider);
    final (payIcon, payColor, _) = paymentStyle(context, state.payment);
    final count = items.fold(0, (s, i) => s + i.quantity);

    Widget line(
      IconData icon,
      String title,
      List<String> lines, {
      Color? color,
    }) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color ?? context.colors.accent),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.titleSmall),
              for (final l in lines) Text(l, style: context.text.bodySmall),
            ],
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _StepHeader('Review Order', 'Check everything before placing.'),
        ReviewSection(
          title: 'Items ($count)',
          child: Column(
            children: [for (final i in items) CartItemTile(item: i)],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ReviewSection(
          title: 'Delivery Address',
          onEdit: () => notifier.goTo(CheckoutStep.address),
          child: address == null
              ? Text(
                  'No address selected',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.sale,
                  ),
                )
              : line(LucideIcons.mapPin, address.fullName, [
                  address.singleLine,
                  address.phone,
                ]),
        ),
        const SizedBox(height: AppSpacing.md),
        ReviewSection(
          title: 'Shipping',
          onEdit: () => notifier.goTo(CheckoutStep.shipping),
          child: line(
            state.delivery == DeliveryOption.express
                ? LucideIcons.zap
                : LucideIcons.truck,
            state.delivery.title,
            [state.delivery.eta],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ReviewSection(
          title: 'Payment',
          onEdit: () => notifier.goTo(CheckoutStep.payment),
          child: line(payIcon, state.payment.title, [
            state.payment == PaymentMethod.cod
                ? 'Pay on delivery'
                : 'Demo preview · no payment taken',
          ], color: payColor),
        ),
        const SizedBox(height: AppSpacing.md),
        OrderSummaryCard.fromSummary(summary),
        const SizedBox(height: AppSpacing.lg),
        const NoticeBanner(
          icon: LucideIcons.flaskConical,
          message:
              'This is a demo. Placing the order creates a sample '
              'reference on this device only. No real order or payment '
              'is made.',
        ),
      ],
    );
  }
}
