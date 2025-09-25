import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class User {
  final int id;
  final String fullName;
  final String token;

  User({required this.id, required this.fullName, required this.token});

  factory User.fromJson(Map<String, dynamic> json, String token) {
    return User(id: json['id'], fullName: json['full_name'], token: token);
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'full_name': fullName, 'token': token};
  }
}

class AuthManager {
  static const _userKey = 'current_user';

  static Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  static Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString(_userKey);
    if (userString != null) {
      final userMap = jsonDecode(userString);
      return User(id: userMap['id'], fullName: userMap['full_name'], token: userMap['token']);
    }
    return null;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }
}