import 'package:equatable/equatable.dart';

import '../../core/utils/formatters.dart';

/// One purchased line captured at checkout time.
class OrderLine extends Equatable {
  const OrderLine({
    required this.productId,
    required this.title,
    required this.unitPrice,
    required this.quantity,
  });

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    productId: (json['productId'] as num).toInt(),
    title: json['title'] as String? ?? '',
    unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
    quantity: (json['quantity'] as num?)?.toInt() ?? 1,
  );

  final int productId;
  final String title;
  final double unitPrice;
  final int quantity;

  double get lineTotal => unitPrice * quantity;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'title': title,
    'unitPrice': unitPrice,
    'quantity': quantity,
  };

  @override
  List<Object?> get props => [productId, title, unitPrice, quantity];
}

/// Persisted order receipt created by the simulated checkout.
class OrderReceipt extends Equatable {
  const OrderReceipt({
    required this.id,
    required this.placedAt,
    required this.lines,
    required this.total,
  });

  factory OrderReceipt.fromJson(Map<String, dynamic> json) => OrderReceipt(
    id: json['id'] as String,
    placedAt: DateTime.parse(json['placedAt'] as String),
    lines:
        (json['lines'] as List<dynamic>?)
            ?.map((line) => OrderLine.fromJson(line as Map<String, dynamic>))
            .toList() ??
        const [],
    total: (json['total'] as num?)?.toDouble() ?? 0,
  );

  final String id;
  final DateTime placedAt;
  final List<OrderLine> lines;
  final double total;

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  /// Short reference shown in the UI and notification (last 6 characters).
  String get shortId {
    final compact = id.replaceAll('-', '');
    return compact.length <= 8
        ? compact
        : compact.substring(compact.length - 8);
  }

  String get formattedTotal => Formatters.price(total);

  Map<String, dynamic> toJson() => {
    'id': id,
    'placedAt': placedAt.toIso8601String(),
    'lines': lines.map((line) => line.toJson()).toList(),
    'total': total,
  };

  @override
  List<Object?> get props => [id, placedAt, lines, total];
}
