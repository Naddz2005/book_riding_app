import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/account_model.dart';
import '../models/account_pagination_model.dart';

class AccountService {
  final Dio _dio = ApiClient.dio;

  Future<Map<String, dynamic>> getAccounts({
    int page = 1,
    int limit = 10,
    String? keyword,
    String? role,
    String? status,
  }) async {
    try {
      final response = await _dio.get(
        '/admin/accounts',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (keyword != null && keyword.trim().isNotEmpty)
            'keyword': keyword.trim(),
          if (role != null && role.isNotEmpty) 'role': role,
          if (status != null && status.isNotEmpty) 'status': status,
        },
      );

      final json = Map<String, dynamic>.from(response.data);

      if (json['success'] != true || json['data'] is! Map) {
        throw Exception(
          json['message'] ?? 'Không thể tải danh sách tài khoản.',
        );
      }

      final data = Map<String, dynamic>.from(json['data']);

      final accounts = (data['accounts'] as List)
          .map((item) => AccountModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();

      final pagination = AccountPaginationModel.fromJson(
        Map<String, dynamic>.from(data['pagination']),
      );

      return {'accounts': accounts, 'pagination': pagination};
    } on DioException catch (e) {
      final data = e.response?.data;

      if (data is Map && data['message'] != null) {
        throw Exception(data['message'].toString());
      }

      if (e.response == null) {
        throw Exception('Không thể kết nối Backend.');
      }

      throw Exception('Không thể tải danh sách tài khoản.');
    }
  }

  Future<void> updateAccountStatus({
    required String accountId,
    required String status,
  }) async {
    try {
      final response = await _dio.patch(
        '/admin/accounts/$accountId/status',
        data: {'status': status},
      );

      final json = Map<String, dynamic>.from(response.data);

      if (json['success'] != true) {
        throw Exception(
          json['message'] ?? 'Không thể cập nhật trạng thái tài khoản.',
        );
      }
    } on DioException catch (e) {
      final data = e.response?.data;

      if (data is Map && data['message'] != null) {
        throw Exception(data['message'].toString());
      }

      if (e.response == null) {
        throw Exception('Không thể kết nối Backend.');
      }

      throw Exception('Cập nhật trạng thái tài khoản thất bại.');
    }
  }
}
