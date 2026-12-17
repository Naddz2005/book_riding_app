import 'package:flutter/foundation.dart';

import '../models/passenger_model.dart';
import '../services/auth_service.dart';
import '../core/storage/secure_storage.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final SecureStorage _secureStorage = SecureStorage();

  PassengerModel? _passenger;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _errorMessage;

  PassengerModel? get passenger => _passenger;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;

  // Cập nhật trạng thái loading
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Xóa thông báo lỗi cũ
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Đăng ký
  Future<bool> register({
    required String tenDangNhap,
    required String email,
    required String soDienThoai,
    required String matKhau,
    required String hoTen,
    required String ngaySinh,
    required String gioiTinh,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _authService.register(
        data: {
          'ten_dang_nhap': tenDangNhap,
          'email': email,
          'so_dien_thoai': soDienThoai,
          'mat_khau': matKhau,
          'ho_ten': hoTen,
          'ngay_sinh': ngaySinh,
          'gioi_tinh': gioiTinh,
        },
      );

      _passenger = result.passenger;
      _isAuthenticated = true;

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isAuthenticated = false;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Đăng nhập
  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _authService.login(
        data: {'identifier': identifier, 'password': password},
      );

      _passenger = result.passenger;
      _isAuthenticated = true;

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isAuthenticated = false;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Lấy thông tin tài khoản hiện tại
  Future<bool> getMe() async {
    try {
      final result = await _authService.getMe();

      _passenger = result;
      _isAuthenticated = true;
      _errorMessage = null;

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // Cập nhật thông tin hồ sơ hành khách
  Future<bool> updateProfile({
    required String hoTen,
    required String email,
    required String soDienThoai,
    required String ngaySinh,
    required String gioiTinh,
    String? anhDaiDien,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final updatedPassenger = await _authService.updateProfile(
        data: {
          'ho_ten': hoTen,
          'email': email.isEmpty ? null : email,
          'so_dien_thoai': soDienThoai,
          'ngay_sinh': ngaySinh.isEmpty ? null : ngaySinh,
          'gioi_tinh': gioiTinh.isEmpty ? null : gioiTinh,
          'anh_dai_dien': anhDaiDien,
        },
      );

      _passenger = updatedPassenger;
      _isAuthenticated = true;

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Kiểm tra trạng thái đăng nhập khi mở ứng dụng
  Future<void> checkAuth() async {
    _setLoading(true);

    try {
      final hasToken = await _secureStorage.hasToken();

      if (!hasToken) {
        _isAuthenticated = false;
        _passenger = null;
        return;
      }

      final success = await getMe();

      if (!success) {
        await _authService.logout();
        _isAuthenticated = false;
        _passenger = null;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isAuthenticated = false;
      _passenger = null;
      await _authService.logout();
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  // Đăng xuất
  Future<void> logout() async {
    _setLoading(true);

    try {
      await _authService.logout();
    } finally {
      _passenger = null;
      _isAuthenticated = false;
      _errorMessage = null;
      _setLoading(false);
    }
  }
}
