import '../models/cart_item.dart';
import '../models/order.dart';
import 'mock_products.dart';

const _address = ShippingAddress(
  fullName: 'Ayesha Rahman',
  phone: '01712345678',
  address: 'House 18, Road 7, Block C',
  area: 'Banani',
  city: 'Dhaka',
);

final mockOrders = <Order>[
  Order(
    id: 'NV-20418',
    placedAt: DateTime(2026, 10, 22, 14, 35),
    status: OrderStatus.shipped,
    trackingStep: 2,
    items: [
      CartItem(product: mockProducts[2], quantity: 1, colorName: 'Maroon'),
      CartItem(product: mockProducts[6], quantity: 2, size: '12ml'),
    ],
    address: _address,
    delivery: DeliveryOption.express,
    payment: PaymentMethod.bkash,
    subtotal: 3790,
    shipping: 150,
    discount: 0,
  ),
  Order(
    id: 'NV-20377',
    placedAt: DateTime(2026, 10, 9, 11, 10),
    status: OrderStatus.delivered,
    trackingStep: 4,
    items: [
      CartItem(
        product: mockProducts[0],
        quantity: 2,
        size: 'L',
        colorName: 'White',
      ),
      CartItem(
        product: mockProducts[3],
        quantity: 1,
        size: '32',
        colorName: 'Indigo',
      ),
    ],
    address: _address,
    delivery: DeliveryOption.standard,
    payment: PaymentMethod.cod,
    subtotal: 3470,
    shipping: 0,
    discount: 347,
  ),
  Order(
    id: 'NV-20302',
    placedAt: DateTime(2026, 9, 26, 19, 45),
    status: OrderStatus.processing,
    trackingStep: 1,
    items: [
      CartItem(product: mockProducts[7], quantity: 1, colorName: 'Black'),
    ],
    address: _address,
    delivery: DeliveryOption.standard,
    payment: PaymentMethod.card,
    subtotal: 1850,
    shipping: 80,
    discount: 0,
  ),
  Order(
    id: 'NV-20215',
    placedAt: DateTime(2026, 9, 2, 9, 20),
    status: OrderStatus.cancelled,
    trackingStep: 0,
    items: [
      CartItem(
        product: mockProducts[9],
        quantity: 1,
        size: 'M',
        colorName: 'Blush',
      ),
    ],
    address: _address,
    delivery: DeliveryOption.pickup,
    payment: PaymentMethod.nagad,
    subtotal: 1990,
    shipping: 0,
    discount: 0,
  ),
];
