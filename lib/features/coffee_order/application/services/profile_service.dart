import 'package:coffee_shop/features/coffee_order/application/helpers/api_clients.dart';
import 'package:dio/dio.dart';

class ProfileService {
  /// Mengambil data profil terbaru dari API.
  /// CATATAN: sesuaikan path 'user/$userId' dengan backend Anda.
  Future<Map<String, dynamic>?> getProfile(String userId) async {
    try {
      final Response response = await ApiClient().get('user/$userId');

      dynamic raw = response.data;
      if (raw is Map<String, dynamic> && raw['data'] is Map<String, dynamic>) {
        raw = raw['data'];
      }

      if (raw is Map<String, dynamic>) return raw;
      return null;
    } catch (e) {
      print('Error getProfile: $e');
      return null;
    }
  }

  /// Menyimpan perubahan nama, email, dan nomor telepon.
  Future<bool> updateProfile({
    required String userId,
    required String name,
    required String email,
    required String phone,
  }) async {
    try {
      final Response response = await ApiClient().patch('user/$userId', {
        'name': name,
        'email': email,
        'phone_number': phone,
        'phone': phone,
      });
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error updateProfile: $e');
      return false;
    }
  }

  /// Mengganti password pengguna.
  /// 1. Ambil data user dari API untuk memverifikasi password lama.
  /// 2. Kirim password baru ke API.
  Future<bool> changePassword({
    required String userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    // 1. Verifikasi password lama
    final Response current = await ApiClient().get('user/$userId');

    dynamic raw = current.data;
    if (raw is Map<String, dynamic> && raw['data'] is Map<String, dynamic>) {
      raw = raw['data'];
    }

    final String savedPassword =
        (raw is Map ? raw['password'] : null)?.toString().trim() ?? '';

    if (savedPassword != oldPassword.trim()) {
      throw Exception('Password lama salah.');
    }

    // 2. Simpan password baru
    final Response response = await ApiClient().patch('user/$userId', {
      'password': newPassword,
    });

    return response.statusCode == 200 || response.statusCode == 201;
  }
}