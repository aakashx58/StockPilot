import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/errors/app_exception.dart';
import '../models/cart_item.dart';
import '../models/order_receipt.dart';

/// Persists each user's cart and order receipts in `shared_preferences`.
///
/// Keys are scoped by user id (`cart_<userId>`, `orders_<userId>`) so signing
/// into another account never exposes someone else's cart or orders.
class CartRepository {
  CartRepository(this._prefs);

  final SharedPreferences _prefs;

  static String cartKey(String userId) => 'cart_$userId';
  static String ordersKey(String userId) => 'orders_$userId';

  List<CartItem> loadCart(String userId) {
    final raw = _prefs.getString(cartKey(userId));
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final items = <CartItem>[];
      for (final entry in decoded) {
        final item = CartItem.fromJson(entry as Map<String, dynamic>);
        // A corrupted line must never make the whole cart unusable.
        if (item.product.stock > 0) {
          items.add(
            item.copyWith(
              quantity: item.quantity.clamp(1, item.product.stock),
            ),
          );
        }
      }
      return items;
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveCart(String userId, List<CartItem> items) async {
    final key = cartKey(userId);
    if (items.isEmpty) {
      final removed = await _prefs.remove(key);
      if (!removed && _prefs.containsKey(key)) {
        throw const AppException('Could not save your cart');
      }
      return;
    }
    final saved = await _prefs.setString(
      key,
      jsonEncode(items.map((item) => item.toJson()).toList()),
    );
    if (!saved) throw const AppException('Could not save your cart');
  }

  List<OrderReceipt> loadOrders(String userId) {
    final raw = _prefs.getString(ordersKey(userId));
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map(
            (entry) => OrderReceipt.fromJson(entry as Map<String, dynamic>),
          )
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveOrders(String userId, List<OrderReceipt> orders) async {
    final saved = await _prefs.setString(
      ordersKey(userId),
      jsonEncode(orders.map((order) => order.toJson()).toList()),
    );
    if (!saved) throw const AppException('Could not save your order receipt');
  }
}
