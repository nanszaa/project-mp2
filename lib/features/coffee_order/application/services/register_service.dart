import 'package:coffee_shop/features/coffee_order/application/helpers/api_clients.dart';
import 'package:dio/dio.dart';

class RegisterService {
  Future<Map<String, dynamic>?> registerUser({
    required String name,
    required String email,
    required String password,
    required String phone,
    bool member = false,
  }) async {
    try {
      final data = {
        "name": name,
        "email": email,
        "password": password,
        "phone_number": phone,
        "is_member": member,
      };

      // Coba pastikan endpoint-nya sesuai (misal: 'register' atau 'auth/register')
      final Response response = await ApiClient().post('user', data);

      print(
        'Response Register: ${response.data}',
      ); // <-- Tambahkan ini untuk debugging

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      }
      return null;
    } on DioException catch (e) {
      // Menangkap detail error dari Dio / Backend
      print('Dio Error Register: ${e.response?.data}');
      return null;
    } catch (e) {
      print('Error Register: $e');
      return null;
    }
  }
}
