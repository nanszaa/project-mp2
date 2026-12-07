import 'package:coffee_shop/features/coffee_order/application/helpers/api_clients.dart';
import 'package:coffee_shop/features/coffee_order/domain/entities/voucher.dart';
import 'package:dio/dio.dart';

class VoucherService {
  /// Dipakai notifier (checkout). Error ditelan -> list kosong.
  Future<List<Voucher>> getVouchers() async {
    try {
      return await fetchVouchers();
    } catch (e) {
      print('Error getVoucher: $e');
      return [];
    }
  }

  /// Dipakai halaman Voucher Saya. Error DILEMPAR agar UI bisa
  /// menampilkan pesan gagal + tombol "Coba lagi".
  Future<List<Voucher>> fetchVouchers() async {
    final Response response = await ApiClient().get('vouchers');

    dynamic rawData = response.data;
    if (rawData is Map<String, dynamic> && rawData.containsKey('data')) {
      rawData = rawData['data'];
    }
    if (rawData is! List) return [];

    return rawData
        .whereType<Map>()
        .map((m) => Voucher.fromMap(Map<String, dynamic>.from(m)))
        .toList();
  }
}