import 'package:coffee_shop/features/coffee_order/application/helpers/api_clients.dart';
import 'package:coffee_shop/features/coffee_order/domain/entities/voucher.dart';
import 'package:dio/dio.dart';

class VoucherService {
  Future<List<Voucher>> getVouchers() async {
    try {
      final Response response = await ApiClient().get('vouchers');

      dynamic rawData = response.data;
      if (rawData is Map<String, dynamic> && rawData.containsKey('data')) {
        rawData = rawData['data'];
      }

      if (rawData is List) {
        return rawData.map((item) => Voucher.fromMap(item as Map<String, dynamic>)).toList();
      }

      return [];
    } catch (e) {
      print('Error getVoucher: $e');
      return [];
    }
  }
}