import 'package:flutter/foundation.dart';

import '../models/admin_model.dart';
import '../services/admin_auth_service.dart';
import '../services/auth_storage.dart';

class AuthProvider extends ChangeNotifier {
  final AdminAuthService _authService = AdminAuthService();

  AdminModel? _admin;
  String? _token;

  bool _isLoading = false;
  bool _isInitializing = true;

  AdminModel? get admin => _admin;
  String? get token => _token;

  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;

  bool get isAuthenticated => _token != null && _admin != null;

  AuthProvider() {
    restoreSession();
  }

  // Khôi phục phiên đăng nhập khi mở ứng dụng
  Future<void> restoreSession() async {
    try {
      final savedToken = await AuthStorage.getToken();
      final savedAdmin = await AuthStorage.getAdmin();

      if (savedToken != null && savedToken.isNotEmpty && savedAdmin != null) {
        _token = savedToken;
        _admin = AdminModel.fromJson(savedAdmin);
      }
    } catch (e) {
      await AuthStorage.deleteSession();
      _token = null;
      _admin = null;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  // Đăng nhập
  Future<void> login({
    required String identifier,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _authService.login(
        identifier: identifier,
        password: password,
      );

      if (result.admin.vaiTro != 'ADMIN') {
        throw Exception('Tài khoản không có quyền quản trị.');
      }

      await AuthStorage.saveSession(
        token: result.token,
        admin: result.admin.toJson(),
      );

      _token = result.token;
      _admin = result.admin;

      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Đăng xuất
  Future<void> logout() async {
    await AuthStorage.deleteSession();

    _token = null;
    _admin = null;

    notifyListeners();
  }
}
