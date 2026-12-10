import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/food_category_model.dart';
import '../models/food_category_pagination_model.dart';

class FoodCategoryService {
  final Dio _dio = ApiClient.dio;

  // ==========================================
  // 1. LẤY DANH SÁCH DANH MỤC MÓN ĂN
  // ==========================================
  Future<Map<String, dynamic>> getCategories({
    int? restaurantId,
    String? keyword,
    String? status,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/admin/food-categories',
        queryParameters: {
          if (restaurantId != null) 'restaurantId': restaurantId,
          if (keyword != null && keyword.trim().isNotEmpty)
            'keyword': keyword.trim(),
          if (status != null && status.isNotEmpty) 'status': status,
          'page': page,
          'limit': limit,
        },
      );

      final body = response.data;

      if (body['success'] != true) {
        throw Exception(
          body['message'] ?? 'Không thể tải danh sách danh mục món ăn.',
        );
      }

      final List<dynamic> data = body['data'] ?? [];

      final categories = data
          .map(
            (json) =>
                FoodCategoryModel.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();

      final pagination = FoodCategoryPaginationModel.fromJson(
        Map<String, dynamic>.from(body['pagination'] ?? {}),
      );

      return {'categories': categories, 'pagination': pagination};
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // ==========================================
  // 2. LẤY CHI TIẾT DANH MỤC MÓN ĂN
  // ==========================================
  Future<FoodCategoryModel> getCategoryDetail(String id) async {
    try {
      final response = await _dio.get('/admin/food-categories/$id');

      final body = response.data;

      if (body['success'] != true) {
        throw Exception(
          body['message'] ?? 'Không thể tải thông tin danh mục món ăn.',
        );
      }

      return FoodCategoryModel.fromJson(
        Map<String, dynamic>.from(body['data']),
      );
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // ==========================================
  // 3. THÊM DANH MỤC MÓN ĂN
  // ==========================================
  Future<FoodCategoryModel> createCategory({
    required int restaurantId,
    required String name,
    String? description,
  }) async {
    try {
      final response = await _dio.post(
        '/admin/food-categories',
        data: {
          'restaurantId': restaurantId,
          'name': name.trim(),
          'description': description?.trim(),
        },
      );

      final body = response.data;

      if (body['success'] != true) {
        throw Exception(body['message'] ?? 'Không thể thêm danh mục món ăn.');
      }

      return FoodCategoryModel.fromJson(
        Map<String, dynamic>.from(body['data']),
      );
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // ==========================================
  // 4. CẬP NHẬT DANH MỤC MÓN ĂN
  // ==========================================
  Future<FoodCategoryModel> updateCategory({
    required String id,
    required String name,
    String? description,
  }) async {
    try {
      final response = await _dio.put(
        '/admin/food-categories/$id',
        data: {'name': name.trim(), 'description': description?.trim()},
      );

      final body = response.data;

      if (body['success'] != true) {
        throw Exception(
          body['message'] ?? 'Không thể cập nhật danh mục món ăn.',
        );
      }

      return FoodCategoryModel.fromJson(
        Map<String, dynamic>.from(body['data']),
      );
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // ==========================================
  // 5. XÓA DANH MỤC MÓN ĂN
  // ==========================================
  Future<void> deleteCategory(String id) async {
    try {
      final response = await _dio.delete('/admin/food-categories/$id');

      final body = response.data;

      if (body['success'] != true) {
        throw Exception(body['message'] ?? 'Không thể xóa danh mục món ăn.');
      }
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // ==========================================
  // 6. CẬP NHẬT TRẠNG THÁI DANH MỤC
  // ==========================================
  Future<FoodCategoryModel> updateCategoryStatus({
    required String id,
    required bool status,
  }) async {
    try {
      final response = await _dio.patch(
        '/admin/food-categories/$id/status',
        data: {'status': status},
      );

      final body = response.data;

      if (body['success'] != true) {
        throw Exception(
          body['message'] ?? 'Không thể cập nhật trạng thái danh mục.',
        );
      }

      return FoodCategoryModel.fromJson(
        Map<String, dynamic>.from(body['data']),
      );
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // ==========================================
  // XỬ LÝ THÔNG BÁO LỖI DIO
  // ==========================================
  String _getErrorMessage(DioException e) {
    final responseData = e.response?.data;

    if (responseData is Map<String, dynamic>) {
      return responseData['message']?.toString() ??
          'Đã xảy ra lỗi khi kết nối máy chủ.';
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return 'Kết nối máy chủ quá thời gian chờ.';
    }

    if (e.type == DioExceptionType.connectionError) {
      return 'Không thể kết nối máy chủ. Vui lòng kiểm tra backend.';
    }

    return e.message ?? 'Đã xảy ra lỗi không xác định.';
  }
}
