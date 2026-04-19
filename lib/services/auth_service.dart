import 'package:shared_preferences/shared_preferences.dart';
import '../data/user_data.dart';
import '../models/user_model.dart';

class AuthService {
  static const String keyUserId = "current_user_id";

  // LOGIN
  static Future<UserModel?> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final user = dummyUsers.firstWhere(
        (u) => u.username == username && u.password == password,
      );

      await prefs.setString(keyUserId, user.id);

      return user;
    } catch (e) {
      return null;
    }
  }

  // GET CURRENT USER
  static Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(keyUserId);

    if (id == null) return null;

    try {
      return dummyUsers.firstWhere((u) => u.id == id);
    } catch (e) {
      return null;
    }
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keyUserId);
  }
}