part of 'cart_bloc.dart';

sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

/// Session started: loads the signed-in user's persisted cart and orders when
/// the account has the shopper (non-admin) role.
final class CartStarted extends CartEvent {
  const CartStarted(this.userId, {this.canShop = true});

  final String userId;

  /// RBAC: only shopper accounts (role `user`) can use the cart/checkout.
  final bool canShop;

  @override
  List<Object?> get props => [userId, canShop];
}

final class CartItemAdded extends CartEvent {
  const CartItemAdded(this.product, {this.quantity = 1});

  final Product product;
  final int quantity;

  @override
  List<Object?> get props => [product, quantity];
}

final class CartItemRemoved extends CartEvent {
  const CartItemRemoved(this.productId);

  final int productId;

  @override
  List<Object?> get props => [productId];
}

final class CartItemQuantityChanged extends CartEvent {
  const CartItemQuantityChanged(this.productId, this.quantity);

  final int productId;
  final int quantity;

  @override
  List<Object?> get props => [productId, quantity];
}

final class CartCheckoutRequested extends CartEvent {
  const CartCheckoutRequested();
}

final class CartCleared extends CartEvent {
  const CartCleared();
}
