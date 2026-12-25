part of 'cart_bloc.dart';

enum CartStatus { initial, loading, ready }

final class CartState extends Equatable {
  const CartState({
    this.status = CartStatus.initial,
    this.userId,
    this.canShop = true,
    this.items = const [],
    this.orders = const [],
    this.isCheckingOut = false,
    this.lastOrder,
    this.message,
  });

  final CartStatus status;
  final String? userId;

  /// True only for the shopper role (`user`); admins manage the catalogue.
  final bool canShop;
  final List<CartItem> items;

  /// Newest first; persisted per user.
  final List<OrderReceipt> orders;
  final bool isCheckingOut;

  /// Most recently placed order; a fresh instance triggers the success UI.
  final OrderReceipt? lastOrder;
  final UiMessage? message;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.lineTotal);

  CartItem? itemFor(int productId) =>
      items.where((item) => item.product.id == productId).firstOrNull;

  bool get hasItems => items.isNotEmpty;

  bool get hasOutOfStockItem =>
      items.any((item) => item.product.stock <= 0);

  CartState copyWith({
    CartStatus? status,
    String? userId,
    bool? canShop,
    List<CartItem>? items,
    List<OrderReceipt>? orders,
    bool? isCheckingOut,
    OrderReceipt? lastOrder,
    bool clearLastOrder = false,
    UiMessage? message,
  }) => CartState(
    status: status ?? this.status,
    userId: userId ?? this.userId,
    canShop: canShop ?? this.canShop,
    items: items ?? this.items,
    orders: orders ?? this.orders,
    isCheckingOut: isCheckingOut ?? this.isCheckingOut,
    lastOrder: clearLastOrder ? null : (lastOrder ?? this.lastOrder),
    message: message ?? this.message,
  );

  @override
  List<Object?> get props => [
    status,
    userId,
    canShop,
    items,
    orders,
    isCheckingOut,
    lastOrder,
    message,
  ];
}
