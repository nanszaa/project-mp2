
import 'package:coffee_shop/features/coffee_order/application/helpers/api_clients.dart';
import 'package:coffee_shop/features/coffee_order/application/helpers/user_info.dart';
import 'package:coffee_shop/features/coffee_order/domain/entities/user.dart';

class LoginService {
  Future<List<User>> getUsers() async {
    try {
      final response = await ApiClient().get('user');
      dynamic rawData = response.data;

      if (rawData is Map && rawData.containsKey('data')) {
        rawData = rawData['data'];
      }

      if (rawData is! List) return [];

      return rawData
          .map((item) => User.fromMap(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      print('Error mengambil data pengguna: $e');
      return [];
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final users = await getUsers();

      User? matchedUser;

      for (final user in users) {
        if (user.email.trim() == email.trim() &&
            user.password.trim() == password.trim()) {
          matchedUser = user;
          break;
        }
      }

      if (matchedUser == null) return false;

      final userInfo = UserInfo();
      await userInfo.setToken(matchedUser.email);
      await userInfo.setUserID(matchedUser.id);
      await userInfo.setUsername(matchedUser.name);
      await userInfo.setMember(matchedUser.isMember.toString());

      return true;
    } catch (e) {
      print('Error login: $e');
      return false;
    }
  }
}
