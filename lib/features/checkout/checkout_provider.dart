import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/address.dart';
import '../../data/models/order.dart';
import '../cart/cart_provider.dart';
import '../orders/orders_provider.dart';
import '../profile/address_provider.dart';

enum CheckoutStep {
  address('Address'),
  shipping('Shipping'),
  payment('Payment'),
  review('Review');

  const CheckoutStep(this.title);
  final String title;
}

/// Delivery options offered at checkout (pickup is kept for past orders).
const checkoutDeliveryOptions = [
  DeliveryOption.standard,
  DeliveryOption.express,
];

class CheckoutState {
  const CheckoutState({
    this.step = CheckoutStep.address,
    this.addressId,
    this.delivery = DeliveryOption.standard,
    this.payment = PaymentMethod.cod,
    this.placing = false,
  });

  final CheckoutStep step;
  final String? addressId;
  final DeliveryOption delivery;
  final PaymentMethod payment;
  final bool placing;

  CheckoutState copyWith({
    CheckoutStep? step,
    String? addressId,
    DeliveryOption? delivery,
    PaymentMethod? payment,
    bool? placing,
  }) {
    return CheckoutState(
      step: step ?? this.step,
      addressId: addressId ?? this.addressId,
      delivery: delivery ?? this.delivery,
      payment: payment ?? this.payment,
      placing: placing ?? this.placing,
    );
  }
}

final checkoutProvider =
    NotifierProvider.autoDispose<CheckoutNotifier, CheckoutState>(
      CheckoutNotifier.new,
    );

/// Summary that reflects the delivery option chosen at checkout.
final checkoutSummaryProvider = Provider.autoDispose<CartSummary>((ref) {
  final delivery = ref.watch(checkoutProvider.select((s) => s.delivery));
  return computeSummary(
    ref.watch(cartProvider),
    ref.watch(couponProvider),
    deliveryFee: delivery.fee,
  );
});

/// The chosen address, falling back to the default when the selection
/// was deleted.
final checkoutAddressProvider = Provider.autoDispose<SavedAddress?>((ref) {
  final id = ref.watch(checkoutProvider.select((s) => s.addressId));
  return _resolveAddress(
    id,
    ref.watch(addressesProvider),
    ref.watch(defaultAddressProvider),
  );
});

SavedAddress? _resolveAddress(
  String? id,
  List<SavedAddress> addresses,
  SavedAddress? fallback,
) {
  for (final a in addresses) {
    if (a.id == id) return a;
  }
  return fallback;
}

class CheckoutNotifier extends Notifier<CheckoutState> {
  @override
  CheckoutState build() =>
      CheckoutState(addressId: ref.read(defaultAddressProvider)?.id);

  // Derived providers watch this notifier, so it can't read them back.
  SavedAddress? get _address => _resolveAddress(
    state.addressId,
    ref.read(addressesProvider),
    ref.read(defaultAddressProvider),
  );

  void goTo(CheckoutStep step) => state = state.copyWith(step: step);

  /// Moves back one step; returns false on the first step.
  bool back() {
    if (state.step.index == 0) return false;
    goTo(CheckoutStep.values[state.step.index - 1]);
    return true;
  }

  /// Returns an error message when the current step is incomplete.
  String? next() {
    if (state.step == CheckoutStep.address && _address == null) {
      return 'Add a delivery address to continue';
    }
    if (state.step != CheckoutStep.review) {
      goTo(CheckoutStep.values[state.step.index + 1]);
    }
    return null;
  }

  void selectAddress(String id) => state = state.copyWith(addressId: id);
  void setDelivery(DeliveryOption d) => state = state.copyWith(delivery: d);
  void setPayment(PaymentMethod p) => state = state.copyWith(payment: p);

  /// Simulates placing an order locally. Nothing is sent to a server and
  /// no payment is processed. Returns the demo reference, or `null`.
  Future<String?> placeOrder() async {
    final items = ref.read(cartProvider);
    final address = _address;
    if (items.isEmpty || state.placing) return null;
    if (address == null) {
      goTo(CheckoutStep.address);
      return null;
    }
    final summary = computeSummary(
      items,
      ref.read(couponProvider),
      deliveryFee: state.delivery.fee,
    );

    state = state.copyWith(placing: true);
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (!ref.mounted) return null;

    final id = 'NV-DEMO-${10000 + Random().nextInt(90000)}';
    ref
        .read(ordersProvider.notifier)
        .add(
          Order(
            id: id,
            placedAt: DateTime.now(),
            status: OrderStatus.processing,
            items: items,
            address: address.toShipping(),
            delivery: state.delivery,
            payment: state.payment,
            subtotal: summary.subtotal,
            shipping: summary.shipping,
            discount: summary.discount,
          ),
        );
    ref.read(cartProvider.notifier).clear();
    ref.read(couponProvider.notifier).remove();
    state = state.copyWith(placing: false);
    return id;
  }
}
