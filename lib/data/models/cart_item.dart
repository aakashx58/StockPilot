import 'package:equatable/equatable.dart';

import 'product.dart';

/// A product snapshot plus quantity in the shopper's cart.
class CartItem extends Equatable {
  const CartItem({required this.product, required this.quantity});

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    product: Product.fromJson(json['product'] as Map<String, dynamic>),
    quantity: (json['quantity'] as num?)?.toInt().clamp(1, 1 << 20) ?? 1,
  );

  final Product product;
  final int quantity;

  double get lineTotal => product.price * quantity;

  Map<String, dynamic> toJson() => {
    'product': product.toJson(),
    'quantity': quantity,
  };

  CartItem copyWith({Product? product, int? quantity}) => CartItem(
    product: product ?? this.product,
    quantity: quantity ?? this.quantity,
  );

  @override
  List<Object?> get props => [product, quantity];
}
