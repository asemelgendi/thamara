import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thamra/models/user_model.dart';

class LocalStorageService {
  static Future<void> saveUserToPrefs(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = jsonEncode(user.toJson());
    await prefs.setString('user', userJson);
  }

  static Future<UserModel?> getUserFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    if (userJson != null) {
      return UserModel.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  static Future<void> saveTokenToPrefs(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<String?> getTokenFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token')??"";
  }

  static Future<void> clearUserAndTokenFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.clear();
    await prefs.remove('user');
    await prefs.remove('token');
  }
}
