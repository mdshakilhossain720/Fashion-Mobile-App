import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock/mock_orders.dart';
import '../../data/models/order.dart';

final ordersProvider = NotifierProvider<OrdersNotifier, List<Order>>(
  OrdersNotifier.new,
);

final orderByIdProvider = Provider.family<Order?, String>((ref, id) {
  for (final o in ref.watch(ordersProvider)) {
    if (o.id == id) return o;
  }
  return null;
});

class OrdersNotifier extends Notifier<List<Order>> {
  @override
  List<Order> build() => mockOrders;

  /// Adds a demo order created at checkout to the top of history.
  void add(Order order) => state = [order, ...state];
}

final orderStatusFilterProvider =
    NotifierProvider.autoDispose<OrderStatusFilterNotifier, OrderStatus?>(
      OrderStatusFilterNotifier.new,
    );

class OrderStatusFilterNotifier extends Notifier<OrderStatus?> {
  @override
  OrderStatus? build() => null;

  void select(OrderStatus? status) => state = status;
}

final filteredOrdersProvider = Provider.autoDispose<List<Order>>((ref) {
  final status = ref.watch(orderStatusFilterProvider);
  final orders = ref.watch(ordersProvider);
  return status == null
      ? orders
      : orders.where((o) => o.status == status).toList();
});
