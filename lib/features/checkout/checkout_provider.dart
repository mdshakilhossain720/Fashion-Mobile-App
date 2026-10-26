import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/order.dart';
import '../auth/auth_provider.dart';
import '../cart/cart_provider.dart';
import '../orders/orders_provider.dart';
import '../profile/address_provider.dart';

class CheckoutState {
  const CheckoutState({
    this.fullName = '',
    this.phone = '',
    this.address = '',
    this.area = '',
    this.city = 'Dhaka',
    this.note = '',
    this.delivery = DeliveryOption.standard,
    this.payment = PaymentMethod.cod,
    this.placing = false,
  });

  final String fullName;
  final String phone;
  final String address;
  final String area;
  final String city;
  final String note;
  final DeliveryOption delivery;
  final PaymentMethod payment;
  final bool placing;

  CheckoutState copyWith({
    String? fullName,
    String? phone,
    String? address,
    String? area,
    String? city,
    String? note,
    DeliveryOption? delivery,
    PaymentMethod? payment,
    bool? placing,
  }) {
    return CheckoutState(
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      area: area ?? this.area,
      city: city ?? this.city,
      note: note ?? this.note,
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

class CheckoutNotifier extends Notifier<CheckoutState> {
  @override
  CheckoutState build() {
    final user = ref.read(authProvider);
    final saved = ref.read(defaultAddressProvider);
    if (saved != null) {
      return CheckoutState(
        fullName: saved.fullName,
        phone: saved.phone,
        address: saved.address,
        area: saved.area,
        city: saved.city,
      );
    }
    return CheckoutState(
      fullName: user?.name ?? '',
      phone: user?.phone ?? '',
    );
  }

  void update({
    String? fullName,
    String? phone,
    String? address,
    String? area,
    String? city,
    String? note,
  }) {
    state = state.copyWith(
      fullName: fullName,
      phone: phone,
      address: address,
      area: area,
      city: city,
      note: note,
    );
  }

  void setDelivery(DeliveryOption d) => state = state.copyWith(delivery: d);
  void setPayment(PaymentMethod p) => state = state.copyWith(payment: p);

  /// Simulates placing an order locally. No payment is processed.
  Future<String?> placeOrder() async {
    final items = ref.read(cartProvider);
    if (items.isEmpty || state.placing) return null;
    final summary = ref.read(checkoutSummaryProvider);

    state = state.copyWith(placing: true);
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!ref.mounted) return null;

    final id = 'NV-${20500 + Random().nextInt(400)}';
    ref.read(ordersProvider.notifier).add(
          Order(
            id: id,
            placedAt: DateTime.now(),
            status: OrderStatus.processing,
            items: items,
            address: ShippingAddress(
              fullName: state.fullName.trim(),
              phone: state.phone.trim(),
              address: state.address.trim(),
              area: state.area.trim(),
              city: state.city,
            ),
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
