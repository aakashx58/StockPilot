import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/enums/cart_status.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/ui_message.dart';
import '../../../data/models/cart_item.dart';
import '../../../data/models/order_receipt.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/cart_repository.dart';

part 'cart_event.dart';
part 'cart_state.dart';

/// Per-session shopping cart: persists items per user, clamps quantities to
/// available stock and performs a simulated checkout that records a receipt,
/// clears the cart and emits [CartState.lastOrder] for the success UI + local
/// notification.
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc(this._repository) : super(const CartState()) {
    on<CartStarted>(_onStarted);
    on<CartItemAdded>(_onItemAdded);
    on<CartItemRemoved>(_onItemRemoved);
    on<CartItemQuantityChanged>(_onQuantityChanged);
    on<CartCheckoutRequested>(_onCheckoutRequested);
    on<CartCleared>(_onCleared);
  }

  static const checkoutDelay = Duration(milliseconds: 650);

  final CartRepository _repository;

  Future<void> _onStarted(
    CartStarted event,
    Emitter<CartState> emit,
  ) async {
    final userId = event.userId.trim();
    if (userId.isEmpty || !event.canShop) {
      // Adjusted accounts (admin) do not get a cart or persisted receipts.
      emit(
        CartState(
          status: CartStatus.ready,
          userId: userId.isEmpty ? null : userId,
          canShop: event.canShop,
        ),
      );
      return;
    }
    emit(
      CartState(
        status: CartStatus.loading,
        userId: userId,
        items: _repository.loadCart(userId),
        orders: _repository.loadOrders(userId),
      ),
    );
    emit(
      CartState(
        status: CartStatus.ready,
        userId: userId,
        items: _repository.loadCart(userId),
        orders: _repository.loadOrders(userId),
      ),
    );
  }

  Future<void> _onItemAdded(
    CartItemAdded event,
    Emitter<CartState> emit,
  ) async {
    if (!state.canShop) {
      AppLogger.warn(
        'Blocked add-to-cart: admin accounts cannot shop',
        tag: 'rbac',
      );
      return;
    }
    if (state.status != CartStatus.ready || state.isCheckingOut) return;
    final userId = state.userId;
    if (userId == null) return;

    final product = event.product;
    if (product.stock <= 0) {
      emit(
        state.copyWith(
          message: UiMessage('"${product.title}" is out of stock', isError: true),
        ),
      );
      return;
    }

    final index = state.items.indexWhere((item) => item.product.id == product.id);
    final existing = index < 0 ? null : state.items[index];
    if (existing != null && existing.quantity >= product.stock) {
      emit(
        state.copyWith(
          message: UiMessage(
            'Only ${product.stock} of "${product.title}" available',
            isError: true,
          ),
        ),
      );
      return;
    }

    final nextQuantity = min(
      product.stock,
      (existing?.quantity ?? 0) + max(1, event.quantity),
    ).toInt();
    final nextItems = [...state.items];
    if (existing == null) {
      nextItems.add(CartItem(product: product, quantity: nextQuantity));
    } else {
      nextItems[index] = existing.copyWith(
        product: product,
        quantity: nextQuantity,
      );
    }

    await _persist(
      emit,
      userId: userId,
      items: nextItems,
      message: UiMessage('Added "${product.title}" to cart'),
      action: 'add to cart',
    );
  }

  Future<void> _onItemRemoved(
    CartItemRemoved event,
    Emitter<CartState> emit,
  ) async {
    if (!state.canShop) return;
    if (state.status != CartStatus.ready || state.isCheckingOut) return;
    final userId = state.userId;
    if (userId == null) return;
    final index = state.items.indexWhere(
      (item) => item.product.id == event.productId,
    );
    if (index < 0) return;
    final removed = state.items[index];
    final nextItems = [...state.items]..removeAt(index);
    await _persist(
      emit,
      userId: userId,
      items: nextItems,
      message: UiMessage('Removed "${removed.product.title}" from cart'),
      action: 'remove from cart',
    );
  }

  Future<void> _onQuantityChanged(
    CartItemQuantityChanged event,
    Emitter<CartState> emit,
  ) async {
    if (!state.canShop) return;
    if (state.status != CartStatus.ready || state.isCheckingOut) return;
    final userId = state.userId;
    if (userId == null) return;
    final index = state.items.indexWhere(
      (item) => item.product.id == event.productId,
    );
    if (index < 0) return;
    final item = state.items[index];
    final maxQuantity = max(1, item.product.stock);
    final quantity = event.quantity.clamp(1, maxQuantity).toInt();
    if (quantity == item.quantity) return;

    final nextItems = [...state.items];
    nextItems[index] = item.copyWith(quantity: quantity);
    await _persist(emit, userId: userId, items: nextItems, action: 'update cart');
  }

  Future<void> _onCleared(
    CartCleared event,
    Emitter<CartState> emit,
  ) async {
    if (!state.canShop) return;
    if (state.status != CartStatus.ready || state.isCheckingOut) return;
    final userId = state.userId;
    if (userId == null || state.items.isEmpty) return;
    await _persist(
      emit,
      userId: userId,
      items: const [],
      message: UiMessage('Cart cleared'),
      action: 'clear cart',
    );
  }

  Future<void> _onCheckoutRequested(
    CartCheckoutRequested event,
    Emitter<CartState> emit,
  ) async {
    if (!state.canShop) {
      AppLogger.warn(
        'Blocked checkout: admin accounts cannot place orders',
        tag: 'rbac',
      );
      return;
    }
    if (state.status != CartStatus.ready || state.isCheckingOut) return;
    final userId = state.userId;
    if (userId == null) return;
    if (state.items.isEmpty) {
      emit(
        state.copyWith(
          message: UiMessage('Your cart is empty', isError: true),
        ),
      );
      return;
    }
    if (state.hasOutOfStockItem) {
      emit(
        state.copyWith(
          message: UiMessage(
            'Remove out-of-stock items before checking out.',
            isError: true,
          ),
        ),
      );
      return;
    }

    // Clamp to current stock in case an item's stock changed after it was
    // added to the cart. Out-of-stock lines were rejected above.
    final adjusted = [
      for (final item in state.items)
        item.copyWith(
          quantity: min(item.quantity, max(1, item.product.stock)),
        ),
    ].where((item) => item.quantity > 0).toList();
    final total = double.parse(
      adjusted.fold<double>(0, (sum, item) => sum + item.lineTotal)
        .toStringAsFixed(2),
    );

    emit(state.copyWith(isCheckingOut: true));
    await Future<void>.delayed(checkoutDelay);

    final placedAt = DateTime.now();
    final receipt = OrderReceipt(
      id: _newOrderId(placedAt),
      placedAt: placedAt,
      lines: [
        for (final item in adjusted)
          OrderLine(
            productId: item.product.id,
            title: item.product.title,
            unitPrice: item.product.price,
            quantity: item.quantity,
          ),
      ],
      total: total,
    );
    final orders = [receipt, ...state.orders];

    try {
      await _repository.saveOrders(userId, orders);
      await _repository.saveCart(userId, const []);
      AppLogger.info(
        'Order placed: ${receipt.id} - ${receipt.itemCount} items, '
        '\$${receipt.total.toStringAsFixed(2)}',
        tag: 'cart',
      );
      emit(
        state.copyWith(
          items: const [],
          orders: orders,
          isCheckingOut: false,
          lastOrder: receipt,
          message: UiMessage('Order ${receipt.shortId} placed'),
        ),
      );
    } catch (error) {
      final message = error is AppException
          ? error.message
          : 'Could not place your order. Please try again.';
      AppLogger.warn('Checkout failed: $message', tag: 'cart');
      emit(
        state.copyWith(
          items: adjusted,
          isCheckingOut: false,
          message: UiMessage(message, isError: true),
        ),
      );
    }
  }

  Future<void> _persist(
    Emitter<CartState> emit, {
    required String userId,
    required List<CartItem> items,
    UiMessage? message,
    required String action,
  }) async {
    try {
      await _repository.saveCart(userId, items);
      emit(state.copyWith(items: items, message: message));
    } catch (error) {
      final text = error is AppException
          ? error.message
          : 'Could not $action. Please try again.';
      AppLogger.warn('Cart $action failed: $text', tag: 'cart');
      emit(state.copyWith(message: UiMessage(text, isError: true)));
    }
  }

  String _newOrderId(DateTime time) {
    String two(int value) => value.toString().padLeft(2, '0');
    final date = '${time.year}${two(time.month)}${two(time.day)}';
    final suffix = time.microsecondsSinceEpoch
        .toRadixString(36)
        .toUpperCase()
        .padLeft(4, '0');
    return 'SP-$date-$suffix';
  }
}

