import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../services/profile_service.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileService _profileService = ProfileService();

  Map<String, dynamic>? _profile;

  bool _isLoading = false;
  bool _isUpdating = false;
  bool _isChangingPassword = false;

  String? _errorMessage;
  String? _successMessage;

  Map<String, dynamic>? get profile => _profile;

  bool get isLoading => _isLoading;
  bool get isUpdating => _isUpdating;
  bool get isChangingPassword => _isChangingPassword;

  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  String get username => _profile?['ten_dang_nhap']?.toString() ?? '';

  String get email => _profile?['email']?.toString() ?? '';

  String get phone => _profile?['so_dien_thoai']?.toString() ?? '';

  String get role => _profile?['vai_tro']?.toString() ?? 'ADMIN';

  // Lấy thông tin hồ sơ Admin.
  Future<bool> fetchMyProfile() async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      _profile = await _profileService.getMyProfile();
      return true;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cập nhật thông tin hồ sơ.
  Future<bool> updateProfile({
    required String username,
    required String email,
    String? phone,
  }) async {
    _isUpdating = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      _profile = await _profileService.updateProfile(
        username: username,
        email: email,
        phone: phone,
      );

      _successMessage = 'Cập nhật hồ sơ thành công.';
      return true;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  // Đổi mật khẩu.
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _isChangingPassword = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await _profileService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );

      _successMessage = 'Đổi mật khẩu thành công.';
      return true;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      return false;
    } finally {
      _isChangingPassword = false;
      notifyListeners();
    }
  }

  // Xóa thông báo.
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  // Lấy thông báo lỗi từ Dio.
  String _extractErrorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;

      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }

      if (error.response?.statusCode == 401) {
        return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
      }

      if (error.response?.statusCode == 403) {
        return 'Bạn không có quyền thực hiện thao tác này.';
      }

      return error.message ?? 'Không thể kết nối đến máy chủ.';
    }

    return error.toString().replaceFirst('Exception: ', '');
  }
}
