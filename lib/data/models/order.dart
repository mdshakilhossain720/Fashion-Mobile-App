import 'package:flutter/painting.dart';

import '../../app/theme/app_colors.dart';
import 'cart_item.dart';

enum OrderStatus {
  processing('Processing', AppColors.warning),
  shipped('Shipped', AppColors.info),
  delivered('Delivered', AppColors.success),
  cancelled('Cancelled', AppColors.sale);

  const OrderStatus(this.label, this.color);
  final String label;
  final Color color;
}

enum DeliveryOption {
  // Sample fees for the demo UI, not real shipping quotes.
  standard('Standard Delivery', '3–5 business days', 60),
  express('Express Delivery', '1–2 business days', 120),
  pickup('Store Pickup', 'Ready in 24 hours · Banani', 0);

  const DeliveryOption(this.title, this.eta, this.fee);
  final String title;
  final String eta;
  final int fee;
}

enum PaymentMethod {
  cod('Cash on Delivery', 'Pay when your order arrives'),
  bkash('bKash', 'Mobile wallet · demo'),
  nagad('Nagad', 'Mobile wallet · demo'),
  card('Credit / Debit Card', 'Visa, Mastercard, Amex · demo');

  const PaymentMethod(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

class ShippingAddress {
  const ShippingAddress({
    required this.fullName,
    required this.phone,
    required this.address,
    required this.area,
    required this.city,
  });

  final String fullName;
  final String phone;
  final String address;
  final String area;
  final String city;

  String get singleLine => '$address, $area, $city';
}

class Order {
  const Order({
    required this.id,
    required this.placedAt,
    required this.status,
    required this.items,
    required this.address,
    required this.delivery,
    required this.payment,
    required this.subtotal,
    required this.shipping,
    required this.discount,
    this.trackingStep = 0,
  });

  final String id;
  final DateTime placedAt;
  final OrderStatus status;
  final List<CartItem> items;
  final ShippingAddress address;
  final DeliveryOption delivery;
  final PaymentMethod payment;
  final int subtotal;
  final int shipping;
  final int discount;

  /// Index into [Order.trackingSteps] that has been reached.
  final int trackingStep;

  int get total => subtotal + shipping - discount;
  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  DateTime get estimatedDelivery =>
      placedAt.add(Duration(days: delivery == DeliveryOption.express ? 2 : 5));

  static const trackingSteps = [
    'Order placed',
    'Confirmed',
    'Shipped',
    'Out for delivery',
    'Delivered',
  ];
}
