import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';

class ProfileService {
  final Dio _dio = ApiClient.dio;

  // Lấy thông tin Admin hiện tại.
  Future<Map<String, dynamic>> getMyProfile() async {
    try {
      final response = await _dio.get('/admin/auth/me');

      return _extractAdminData(response.data);
    } on DioException {
      rethrow;
    }
  }

  // Cập nhật thông tin hồ sơ Admin.
  Future<Map<String, dynamic>> updateProfile({
    required String username,
    required String email,
    String? phone,
  }) async {
    try {
      final response = await _dio.patch(
        '/admin/profile',
        data: {
          'ten_dang_nhap': username,
          'email': email,
          'so_dien_thoai': phone,
        },
      );

      return _extractAdminData(response.data);
    } on DioException {
      rethrow;
    }
  }

  // Đổi mật khẩu Admin.
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final response = await _dio.patch(
        '/admin/profile/change-password',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        },
      );

      return _extractAdminData(response.data);
    } on DioException {
      rethrow;
    }
  }

  // Chuẩn hóa dữ liệu trả về từ API.
  Map<String, dynamic> _extractAdminData(dynamic responseData) {
    if (responseData is! Map) {
      throw Exception('Dữ liệu trả về từ máy chủ không hợp lệ.');
    }

    final response = Map<String, dynamic>.from(responseData);
    final data = response['data'];

    if (data is Map) {
      final result = Map<String, dynamic>.from(data);

      if (result['admin'] is Map) {
        return Map<String, dynamic>.from(result['admin']);
      }

      return result;
    }

    if (response['admin'] is Map) {
      return Map<String, dynamic>.from(response['admin']);
    }

    return response;
  }
}
