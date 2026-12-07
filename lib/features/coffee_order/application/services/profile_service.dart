
import 'package:coffee_shop/features/coffee_order/application/helpers/api_clients.dart';
import 'package:dio/dio.dart';

class ProfileService {
  // Mengambil profil pengguna dari Kaylabs.
  Future<Map<String, dynamic>?> getProfile(String userId) async {
    try {
      // Percobaan pertama: ambil data langsung berdasarkan ID.
      try {
        final Response response =
            await ApiClient().get('user/$userId');

        final profile = _extractProfile(response.data, userId);

        if (profile != null) {
          return _normalizeProfile(profile);
        }
      } catch (e) {
        // Jika endpoint berdasarkan ID gagal, lanjut mencari dari daftar user.
        print('Pengambilan profil berdasarkan ID gagal: $e');
      }

      // Percobaan kedua: ambil daftar pengguna.
      final Response response = await ApiClient().get('user');

      final profile = _extractProfile(response.data, userId);

      if (profile != null) {
        return _normalizeProfile(profile);
      }

      print('Pengguna dengan ID $userId tidak ditemukan.');
      print('Respons API: ${response.data}');

      return null;
    } catch (e) {
      throw Exception('Gagal mengambil profil: $e');
    }
  }

  // Membaca data dari berbagai bentuk respons API.
  Map<String, dynamic>? _extractProfile(
    dynamic data,
    String userId,
  ) {
    if (data is List) {
      for (final item in data) {
        final result = _extractProfile(item, userId);

        if (result != null) {
          return result;
        }
      }

      return null;
    }

    if (data is! Map) {
      return null;
    }

    final map = Map<String, dynamic>.from(data);

    final id = map['id']?.toString() ??
        map['user_id']?.toString();

    if (id == userId) {
      return map;
    }

    // Periksa kemungkinan data berada di dalam pembungkus respons.
    for (final key in ['data', 'user', 'result']) {
      if (map.containsKey(key)) {
        final result = _extractProfile(map[key], userId);

        if (result != null) {
          return result;
        }
      }
    }

    return null;
  }

  // Menyamakan nama kolom nomor telepon.
  Map<String, dynamic> _normalizeProfile(
    Map<String, dynamic> profile,
  ) {
    final result = Map<String, dynamic>.from(profile);

    result['phone_number'] =
        profile['phone_number'] ??
        profile['phone'] ??
        profile['telephone'] ??
        profile['telp'] ??
        profile['no_telp'] ??
        '';

    return result;
  }

  // Memperbarui profil pengguna.
  Future<bool> updateProfile({
    required String userId,
    required String name,
    required String email,
    required String phone,
  }) async {
    try {
      final response = await ApiClient().patch(
        'user/$userId',
        {
          'name': name,
          'email': email,
          'phone_number': phone,
        },
      );

      return response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204;
    } catch (e) {
      throw Exception('Gagal memperbarui profil: $e');
    }
  }

  // Mengubah password pengguna.
  Future<bool> changePassword({
    required String userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final profile = await getProfile(userId);

      if (profile == null) {
        throw Exception('Data pengguna tidak ditemukan.');
      }

      if (profile['password']?.toString() != oldPassword) {
        throw Exception('Password lama tidak sesuai.');
      }

      final response = await ApiClient().patch(
        'user/$userId',
        {
          'password': newPassword,
        },
      );

      return response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204;
    } catch (e) {
      throw Exception('Gagal mengganti password: $e');
    }
  }
}
