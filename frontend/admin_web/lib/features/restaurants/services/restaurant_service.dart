import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/restaurant_model.dart';
import '../models/restaurant_pagination_model.dart';

class RestaurantService {
  final Dio _dio = ApiClient.dio;

  // =====================================================
  // 1. LẤY DANH SÁCH NHÀ HÀNG
  // GET /api/admin/restaurants
  // =====================================================

  Future<Map<String, dynamic>> getRestaurants({
    String? keyword,
    String? status,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final Map<String, dynamic> queryParameters = {
        'page': page,
        'limit': limit,
      };

      if (keyword != null && keyword.trim().isNotEmpty) {
        queryParameters['keyword'] = keyword.trim();
      }

      if (status != null && status.isNotEmpty) {
        queryParameters['status'] = status;
      }

      final response = await _dio.get(
        '/admin/restaurants',
        queryParameters: queryParameters,
      );

      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        throw Exception(body['message'] ?? 'Không thể tải danh sách nhà hàng.');
      }

      // API trả về data là một mảng nhà hàng.
      final List<dynamic> data = body['data'] ?? [];

      final restaurants = data
          .map((json) => RestaurantModel.fromJson(json as Map<String, dynamic>))
          .toList();

      // Pagination nằm bên ngoài data.
      final pagination = RestaurantPaginationModel.fromJson(
        body['pagination'] as Map<String, dynamic>? ?? {},
      );

      return {'restaurants': restaurants, 'pagination': pagination};
    } on DioException catch (e) {
      throw Exception(_getDioErrorMessage(e));
    } catch (e) {
      rethrow;
    }
  }

  // =====================================================
  // 2. LẤY CHI TIẾT NHÀ HÀNG
  // GET /api/admin/restaurants/:id
  // =====================================================

  Future<RestaurantModel> getRestaurantDetail(String id) async {
    try {
      final response = await _dio.get('/admin/restaurants/$id');

      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        throw Exception(body['message'] ?? 'Không thể tải thông tin nhà hàng.');
      }

      final data = body['data'] as Map<String, dynamic>;

      return RestaurantModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(_getDioErrorMessage(e));
    } catch (e) {
      rethrow;
    }
  }

  // =====================================================
  // 3. CẬP NHẬT TRẠNG THÁI NHÀ HÀNG
  // PATCH /api/admin/restaurants/:id/status
  // =====================================================

  Future<void> updateRestaurantStatus({
    required String id,
    required String status,
  }) async {
    try {
      const validStatuses = ['OPEN', 'CLOSED', 'INACTIVE'];

      if (!validStatuses.contains(status)) {
        throw Exception('Trạng thái nhà hàng không hợp lệ.');
      }

      final response = await _dio.patch(
        '/admin/restaurants/$id/status',
        data: {'status': status},
      );

      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        throw Exception(
          body['message'] ?? 'Không thể cập nhật trạng thái nhà hàng.',
        );
      }
    } on DioException catch (e) {
      throw Exception(_getDioErrorMessage(e));
    } catch (e) {
      rethrow;
    }
  }

  // =====================================================
  // 4. XỬ LÝ THÔNG BÁO LỖI
  // =====================================================

  String _getDioErrorMessage(DioException e) {
    final responseData = e.response?.data;

    if (responseData is Map<String, dynamic>) {
      return responseData['message']?.toString() ?? 'Đã xảy ra lỗi từ máy chủ.';
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return 'Kết nối đến máy chủ quá thời gian chờ.';
    }

    if (e.type == DioExceptionType.connectionError) {
      return 'Không thể kết nối đến máy chủ.';
    }

    return e.message ?? 'Đã xảy ra lỗi không xác định.';
  }
}
