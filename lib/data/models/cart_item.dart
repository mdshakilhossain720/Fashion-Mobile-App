import 'product.dart';

class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
    this.size,
    this.colorName,
  });

  final Product product;
  final int quantity;
  final String? size;
  final String? colorName;

  /// Same product with different variants is a separate line.
  String get key => '${product.id}|${size ?? '-'}|${colorName ?? '-'}';

  int get lineTotal => product.price * quantity;

  String get variantLabel => [
        if (size != null) 'Size $size',
        ?colorName,
      ].join('  ·  ');

  CartItem copyWith({int? quantity}) => CartItem(
        product: product,
        quantity: quantity ?? this.quantity,
        size: size,
        colorName: colorName,
      );

  Map<String, dynamic> toJson() => {
        'productId': product.id,
        'quantity': quantity,
        'size': size,
        'color': colorName,
      };
}
