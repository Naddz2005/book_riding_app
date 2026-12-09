import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/driver_model.dart';
import '../models/driver_pagination_model.dart';

class DriverService {
  final Dio _dio = ApiClient.dio;

  Future<Map<String, dynamic>> getDrivers({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/admin/drivers',
        queryParameters: {'page': page, 'limit': limit},
      );

      final body = response.data;

      if (body is! Map || body['success'] != true) {
        throw Exception(
          body is Map
              ? body['message'] ?? 'Không thể tải danh sách tài xế.'
              : 'Dữ liệu trả về không hợp lệ.',
        );
      }

      final data = Map<String, dynamic>.from(body['data'] as Map);
      final rawDrivers = data['drivers'];

      if (rawDrivers is! List) {
        throw const FormatException('Danh sách tài xế không đúng định dạng.');
      }

      final drivers = rawDrivers.map((item) {
        return DriverModel.fromJson(Map<String, dynamic>.from(item as Map));
      }).toList();

      final pagination = DriverPaginationModel.fromJson(
        Map<String, dynamic>.from(data['pagination'] as Map),
      );

      return {'drivers': drivers, 'pagination': pagination};
    } on DioException catch (e) {
      throw _getErrorMessage(e, 'Không thể tải danh sách tài xế.');
    }
  }

  Future<DriverModel> getDriverDetail(String driverId) async {
    try {
      final response = await _dio.get('/admin/drivers/$driverId');

      final body = response.data;

      if (body is! Map || body['success'] != true) {
        throw Exception(
          body is Map
              ? body['message'] ?? 'Không thể tải thông tin tài xế.'
              : 'Dữ liệu trả về không hợp lệ.',
        );
      }

      final data = Map<String, dynamic>.from(body['data'] as Map);
      final driverJson = Map<String, dynamic>.from(data['driver'] as Map);

      return DriverModel.fromJson(driverJson);
    } on DioException catch (e) {
      throw _getErrorMessage(e, 'Không thể tải thông tin tài xế.');
    }
  }

  // Duyệt hồ sơ tài xế
  Future<String> approveDriver(String driverId) {
    return _patchDriverStatus(
      driverId,
      'approve',
      'Duyệt hồ sơ tài xế thành công.',
    );
  }

  // Từ chối hồ sơ tài xế
  Future<String> rejectDriver(String driverId) {
    return _patchDriverStatus(
      driverId,
      'reject',
      'Từ chối hồ sơ tài xế thành công.',
    );
  }

  // Tạm khóa tài xế
  Future<String> suspendDriver(String driverId) {
    return _patchDriverStatus(
      driverId,
      'suspend',
      'Tạm khóa tài xế thành công.',
    );
  }

  // Mở khóa tài xế
  Future<String> unsuspendDriver(String driverId) {
    return _patchDriverStatus(
      driverId,
      'unsuspend',
      'Mở khóa tài xế thành công.',
    );
  }

  Future<String> _patchDriverStatus(
    String driverId,
    String action,
    String defaultMessage,
  ) async {
    try {
      final response = await _dio.patch('/admin/drivers/$driverId/$action');

      final body = response.data;

      if (body is! Map || body['success'] != true) {
        throw Exception(
          body is Map
              ? body['message'] ?? defaultMessage
              : 'Dữ liệu trả về không hợp lệ.',
        );
      }

      return body['message']?.toString() ?? defaultMessage;
    } on DioException catch (e) {
      throw _getErrorMessage(e, 'Không thể thực hiện thao tác.');
    }
  }

  Exception _getErrorMessage(DioException e, String defaultMessage) {
    final data = e.response?.data;

    if (data is Map && data['message'] != null) {
      return Exception(data['message'].toString());
    }

    if (e.response == null) {
      return Exception('Không thể kết nối máy chủ. Vui lòng kiểm tra Backend.');
    }

    return Exception(defaultMessage);
  }
}
