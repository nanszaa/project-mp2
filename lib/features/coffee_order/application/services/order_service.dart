import 'package:coffee_shop/features/coffee_order/application/helpers/api_clients.dart';
import 'package:coffee_shop/features/coffee_order/domain/entities/order.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class OrderService {
  Future<List<Order>> getOrders() async {
    try {
      final Response response = await ApiClient().get('order');

      dynamic rawData = response.data;
      if (rawData is Map<String, dynamic> && rawData.containsKey('data')) {
        rawData = rawData['data'];
      }

      if (rawData is List) {
        return rawData
            .map((item) => Order.fromMap(item as Map<String, dynamic>))
            .toList();
      }

      return [];
    } catch (e) {
      print('Error getOrder: $e');
      return [];
    }
  }

  /// Mengambil riwayat pesanan milik satu user dari API.
  /// Berbeda dengan getOrders(), method ini MELEMPAR error (tidak diam-diam
  /// mengembalikan list kosong) sehingga UI bisa menampilkan pesan gagal.
  ///
  /// Filter dikirim ke server lewat query `user_id`. Jika backend mengabaikan
  /// query itu, hasil tetap difilter lagi di sini agar pesanan user lain
  /// tidak pernah tampil.
  Future<List<Order>> fetchOrdersByUser(String userId) async {
    final Response response =
        await ApiClient().get('order?user_id=${Uri.encodeQueryComponent(userId)}');

    dynamic rawData = response.data;
    if (rawData is Map<String, dynamic> && rawData.containsKey('data')) {
      rawData = rawData['data'];
    }
    if (rawData is! List) return [];

    final orders = rawData
        .whereType<Map>()
        .map((m) => Order.fromMap(Map<String, dynamic>.from(m)))
        .where((o) => o.userId == userId)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return orders;
  }

  Future<Order> create(Order order) async {
    final Map<String, dynamic> body = order.toMap();
    debugPrint('[OrderService.create] POST body: $body');

    final response = await ApiClient().post('order', body);
    debugPrint('[OrderService.create] statusCode: ${response.statusCode}');
    debugPrint('[OrderService.create] raw response.data: ${response.data}');

    final dynamic data = response.data;
    String? createdId;

    if (data is Map) {
      // Cek berbagai kemungkinan posisi id di respons backend
      final dynamic candidateId =
          data['id'] ??
          data['order_id'] ??
          data['insertId'] ??
          (data['data'] is Map
              ? (data['data']['id'] ?? data['data']['order_id'])
              : null) ??
          (data['order'] is Map
              ? (data['order']['id'] ?? data['order']['order_id'])
              : null);

      if (candidateId != null && candidateId.toString().trim().isNotEmpty) {
        createdId = candidateId.toString().trim();
      }

      // Jika respons berbentuk objek order lengkap, parse sekalian
      final Map<String, dynamic>? orderMap =
          data['data'] is Map<String, dynamic>
          ? data['data'] as Map<String, dynamic>
          : (data['order'] is Map<String, dynamic>
                ? data['order'] as Map<String, dynamic>
                : (data['items'] != null || data['total_price'] != null
                      ? Map<String, dynamic>.from(data)
                      : null));

      if (orderMap != null) {
        final parsed = Order.fromMap(orderMap);
        return Order(
          id: (parsed.id != null && parsed.id!.isNotEmpty)
              ? parsed.id
              : createdId,
          userId: parsed.userId.isNotEmpty ? parsed.userId : order.userId,
          tableId: (parsed.tableId != null && parsed.tableId!.isNotEmpty)
              ? parsed.tableId
              : order.tableId,
          items: parsed.items.isNotEmpty ? parsed.items : order.items,
          totalPrice: parsed.totalPrice > 0
              ? parsed.totalPrice
              : order.totalPrice,
          orderStatus: parsed.orderStatus.isNotEmpty
              ? parsed.orderStatus
              : order.orderStatus,
          notes: parsed.notes.isNotEmpty ? parsed.notes : order.notes,
          metode: parsed.metode.isNotEmpty ? parsed.metode : order.metode,
          timestamp: parsed.timestamp
        );
      }
    }

    // Fallback jika respons hanya mengembalikan id saja (atau status 200/201 tanpa body detail)
    return Order(
      id: createdId,
      userId: order.userId,
      tableId: order.tableId,
      items: order.items,
      totalPrice: order.totalPrice,
      orderStatus: order.orderStatus,
      notes: order.notes,
      metode: order.metode,
      timestamp: order.timestamp,
    );
  }
}