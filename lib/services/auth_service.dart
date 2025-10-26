import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const String _baseUrl = "https://api.dipoassist.cloud/api/auth";

  static String? _token;
  static Map<String, dynamic>? _user;

  static Future<void> saveToken(String token) async {
    _token = token;
    await _storage.write(key: "auth_token", value: token);
  }

  static Future<String?> getToken() async {
    _token ??= await _storage.read(key: "auth_token");
    return _token;
  }

  static Future<void> clearToken() async {
    _token = null;
    _user = null;
    await _storage.deleteAll();
  }

  static Future<Map<String, dynamic>?> getUser({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _user != null) return _user;

    final token = await getToken();
    if (token == null) return null;

    try {
      final response = await http
          .get(
            Uri.parse("$_baseUrl/get-auth"),
            headers: {
              "Authorization": "Bearer $token",
              "Content-Type": "application/json",
              "Accept": "application/json",
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _user = data;

        final userId = data["data"]?["id"];
        if (userId != null) {
          await _storage.write(key: "user_id", value: userId.toString());
        }

        return _user;
      } else if (response.statusCode == 401) {
        await clearToken();
        return null;
      } else {
        print(
          "⚠️ [AuthService] getUser() failed: ${response.statusCode} - ${response.body}",
        );
        return null;
      }
    } catch (e) {
      print("❌ [AuthService] Network error: $e");
      return null;
    }
  }

  static Map<String, dynamic>? get currentUser => _user;

  static Future<void> refreshUser() async {
    await getUser(forceRefresh: true);
  }

  static Future<String?> getUserId() async {
    return await _storage.read(key: "user_id");
  }
}
