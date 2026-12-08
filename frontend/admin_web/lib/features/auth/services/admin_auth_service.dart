import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/constants/api_constants.dart';
import '../models/admin_auth_response.dart';

class AdminAuthService {
  final Dio _dio = ApiClient.dio;

  Future<AdminAuthResponse> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.adminLogin,
        data: {'identifier': identifier, 'password': password},
      );

      if (response.data is! Map) {
        throw const FormatException('Dữ liệu trả về từ máy chủ không hợp lệ.');
      }

      final json = Map<String, dynamic>.from(response.data);

      if (json['success'] != true) {
        throw Exception(json['message'] ?? 'Đăng nhập thất bại.');
      }

      return AdminAuthResponse.fromJson(json);
    } on DioException catch (e) {
      final responseData = e.response?.data;

      if (responseData is Map && responseData['message'] != null) {
        throw Exception(responseData['message'].toString());
      }

      if (e.response == null) {
        throw Exception(
          'Không thể kết nối máy chủ. Vui lòng kiểm tra Backend.',
        );
      }

      throw Exception('Đăng nhập thất bại. Vui lòng thử lại.');
    }
  }
}
