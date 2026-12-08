import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStorage {
  AuthStorage._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _tokenKey = 'admin_token';
  static const String _adminKey = 'admin_info';

  // Lưu JWT và thông tin Admin
  static Future<void> saveSession({
    required String token,
    required Map<String, dynamic> admin,
  }) async {
    await _storage.write(key: _tokenKey, value: token);

    await _storage.write(key: _adminKey, value: jsonEncode(admin));
  }

  // Lấy JWT
  static Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  // Lấy thông tin Admin
  static Future<Map<String, dynamic>?> getAdmin() async {
    final value = await _storage.read(key: _adminKey);

    if (value == null) return null;

    final decoded = jsonDecode(value);

    if (decoded is! Map) return null;

    return Map<String, dynamic>.from(decoded);
  }

  // Xóa toàn bộ phiên đăng nhập
  static Future<void> deleteSession() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _adminKey);
  }
}
