import 'package:coffee_shop/features/coffee_order/domain/entities/coffee_item.dart';
import 'package:coffee_shop/features/coffee_order/domain/entities/payment.dart';

class Order {
  final String? id;
  final String userId;
  final String? tableId;
  final List<CoffeeItem> items;
  final double totalPrice;
  final String orderStatus;
  final String notes;
  final String metode;
  final DateTime timestamp;

  Order({
    this.id,
    required this.userId,
    this.tableId,
    required this.items,
    required this.totalPrice,
    required this.orderStatus,
    this.notes = '',
    required this.metode,
    required this.timestamp
  });

  static DateTime _parseDateTime(dynamic value) {
    if (value is DateTime) return value;
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value.trim()) ?? DateTime.now();
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return DateTime.now();
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map["id"]?.toString() ?? '',
      userId: map["user_id"]?.toString() ?? '',
      tableId: map["table_id"]?.toString() ?? '',
      // Konversi tiap item menjadi CoffeeItem
      items:
          (map["items"] as List<dynamic>?)
              ?.map((item) => CoffeeItem.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
      totalPrice: (map["total_price"] as num?)?.toDouble() ?? 0.0,
      orderStatus: map["order_status"]?.toString() ?? '',
      notes: map["notes"]?.toString() ?? '',
      metode: map["metode"]?.toString() ?? '',
      timestamp: _parseDateTime(map["timestamp"]),
    );
  }

  factory Order.fromJson(Map<String, dynamic> json) => Order.fromMap(json);

  Map<String, dynamic> toMap() => {
    if (id != null && id!.trim().isNotEmpty) 'id': id!.trim(),
    'user_id': userId,
    if (tableId != null && tableId!.trim().isNotEmpty)
      'table_id': tableId!.trim(),
    'items': items.map((item) => item.toMap()).toList(),
    'total_price': totalPrice,
    'order_status': orderStatus,
    'notes': notes,
    'metode': metode,
    'timestamp': timestamp.toIso8601String(),
  };

  Map<String, dynamic> toJson() => toMap();
}