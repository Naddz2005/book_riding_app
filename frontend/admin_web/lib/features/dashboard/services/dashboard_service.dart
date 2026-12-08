import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';

import '../models/dashboard_overview_model.dart';

class DashboardService {
  final Dio _dio = ApiClient.dio;

  Future<DashboardOverviewModel> getOverview() async {
    try {
      final response = await _dio.get('/admin/dashboard/overview');

      if (response.data is! Map) {
        throw Exception('Dữ liệu Dashboard không hợp lệ.');
      }

      final json = Map<String, dynamic>.from(response.data);

      if (json['success'] != true || json['data'] is! Map) {
        throw Exception(json['message'] ?? 'Không thể tải dữ liệu Dashboard.');
      }

      return DashboardOverviewModel.fromJson(
        Map<String, dynamic>.from(json['data']),
      );
    } on DioException catch (e) {
      final responseData = e.response?.data;

      if (responseData is Map && responseData['message'] != null) {
        throw Exception(responseData['message'].toString());
      }

      if (e.response == null) {
        throw Exception('Không thể kết nối Backend. Hãy kiểm tra máy chủ.');
      }

      throw Exception('Không thể tải dữ liệu Dashboard.');
    }
  }
}
