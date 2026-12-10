import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/service_model.dart';
import '../models/service_pagination_model.dart';

class ServiceService {
  final Dio _dio = ApiClient.dio;

  // ============================================
  // 1. LẤY DANH SÁCH DỊCH VỤ
  // ============================================
  Future<Map<String, dynamic>> getServices({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/admin/services',
        queryParameters: {'page': page, 'limit': limit},
      );

      final body = response.data;

      if (body is! Map || body['success'] != true) {
        throw Exception(_getMessage(body, 'Không thể lấy danh sách dịch vụ.'));
      }

      final data = Map<String, dynamic>.from(body['data']);

      final servicesJson = data['services'] as List? ?? [];

      final services = servicesJson.map((item) {
        return ServiceModel.fromJson(Map<String, dynamic>.from(item));
      }).toList();

      final pagination = ServicePaginationModel.fromJson(data);

      return {'services': services, 'pagination': pagination};
    } on DioException catch (e) {
      throw Exception(_getDioErrorMessage(e));
    } catch (e) {
      rethrow;
    }
  }

  // ============================================
  // 2. LẤY CHI TIẾT DỊCH VỤ
  // ============================================
  Future<ServiceModel> getServiceDetail(String id) async {
    try {
      final response = await _dio.get('/admin/services/$id');

      final body = response.data;

      if (body is! Map || body['success'] != true) {
        throw Exception(_getMessage(body, 'Không thể lấy thông tin dịch vụ.'));
      }

      final data = Map<String, dynamic>.from(body['data']);

      return ServiceModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(_getDioErrorMessage(e));
    } catch (e) {
      rethrow;
    }
  }

  // ============================================
  // 3. THÊM DỊCH VỤ MỚI
  // ============================================
  Future<ServiceModel> createService({
    required String maDichVu,
    required String tenDichVu,
    String? moTa,
    required double giaCoBan,
    required double giaMoiKm,
    required bool trangThai,
  }) async {
    try {
      final response = await _dio.post(
        '/admin/services',
        data: {
          'ma_dich_vu': maDichVu,
          'ten_dich_vu': tenDichVu,
          'mo_ta': moTa,
          'gia_co_ban': giaCoBan,
          'gia_moi_km': giaMoiKm,
          'trang_thai': trangThai,
        },
      );

      final body = response.data;

      if (body is! Map || body['success'] != true) {
        throw Exception(_getMessage(body, 'Không thể thêm dịch vụ.'));
      }

      final data = Map<String, dynamic>.from(body['data']);

      return ServiceModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(_getDioErrorMessage(e));
    } catch (e) {
      rethrow;
    }
  }

  // ============================================
  // 4. CẬP NHẬT THÔNG TIN DỊCH VỤ
  // ============================================
  Future<ServiceModel> updateService({
    required String id,
    required String tenDichVu,
    String? moTa,
    required double giaCoBan,
    required double giaMoiKm,
    required bool trangThai,
  }) async {
    try {
      final response = await _dio.put(
        '/admin/services/$id',
        data: {
          'ten_dich_vu': tenDichVu,
          'mo_ta': moTa,
          'gia_co_ban': giaCoBan,
          'gia_moi_km': giaMoiKm,
          'trang_thai': trangThai,
        },
      );

      final body = response.data;

      if (body is! Map || body['success'] != true) {
        throw Exception(_getMessage(body, 'Không thể cập nhật dịch vụ.'));
      }

      final data = Map<String, dynamic>.from(body['data']);

      return ServiceModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(_getDioErrorMessage(e));
    } catch (e) {
      rethrow;
    }
  }

  // ============================================
  // 5. CẬP NHẬT TRẠNG THÁI DỊCH VỤ
  // ============================================
  Future<void> updateServiceStatus({
    required String id,
    required bool trangThai,
  }) async {
    try {
      final response = await _dio.patch(
        '/admin/services/$id/status',
        data: {'trang_thai': trangThai},
      );

      final body = response.data;

      if (body is! Map || body['success'] != true) {
        throw Exception(
          _getMessage(body, 'Không thể cập nhật trạng thái dịch vụ.'),
        );
      }
    } on DioException catch (e) {
      throw Exception(_getDioErrorMessage(e));
    } catch (e) {
      rethrow;
    }
  }

  // ============================================
  // HÀM HỖ TRỢ XỬ LÝ THÔNG BÁO LỖI
  // ============================================
  String _getMessage(dynamic body, String fallback) {
    if (body is Map && body['message'] != null) {
      return body['message'].toString();
    }

    return fallback;
  }

  String _getDioErrorMessage(DioException e) {
    final responseData = e.response?.data;

    if (responseData is Map && responseData['message'] != null) {
      return responseData['message'].toString();
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra Backend.';
    }

    return e.message ?? 'Đã xảy ra lỗi khi gọi API.';
  }
}
