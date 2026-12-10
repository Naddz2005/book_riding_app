import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/menu_item_model.dart';
import '../models/menu_item_pagination_model.dart';

class MenuItemService {
  final Dio _dio = ApiClient.dio;

  // ==========================================
  // 1. LẤY DANH SÁCH MÓN ĂN
  // ==========================================
  Future<Map<String, dynamic>> getMenuItems({
    int? restaurantId,
    int? categoryId,
    String? keyword,
    bool? status,
    int page = 1,
    int limit = 10,
  }) async {
    final queryParameters = <String, dynamic>{
      'restaurantId': restaurantId,
      'categoryId': categoryId,
      'keyword': keyword,
      'status': status,
      'page': page,
      'limit': limit,
    };

    // Loại bỏ các tham số không được cung cấp.
    queryParameters.removeWhere((key, value) {
      if (value == null) return true;
      if (value is String && value.trim().isEmpty) return true;
      return false;
    });

    final response = await _dio.get(
      '/admin/menu-items',
      queryParameters: queryParameters,
    );

    final responseData = _toMap(response.data);

    final List<dynamic> dataList = responseData['data'] as List<dynamic>? ?? [];

    final paginationData = _toMap(responseData['pagination']);

    return {
      'items': dataList.map((item) {
        return MenuItemModel.fromJson(Map<String, dynamic>.from(item as Map));
      }).toList(),

      'pagination': MenuItemPaginationModel.fromJson(paginationData),
    };
  }

  // ==========================================
  // 2. LẤY CHI TIẾT MÓN ĂN
  // ==========================================
  Future<MenuItemModel> getMenuItemDetail(String id) async {
    final response = await _dio.get('/admin/menu-items/$id');

    final responseData = _toMap(response.data);
    final data = _toMap(responseData['data']);

    return MenuItemModel.fromJson(data);
  }

  // ==========================================
  // 3. THÊM MÓN ĂN
  // ==========================================
  Future<MenuItemModel> createMenuItem({
    required int categoryId,
    required String name,
    String? description,
    required double price,
    String? image,
  }) async {
    final response = await _dio.post(
      '/admin/menu-items',
      data: {
        'categoryId': categoryId,
        'name': name,
        'description': description,
        'price': price,
        'image': image,
      },
    );

    final responseData = _toMap(response.data);
    final data = _toMap(responseData['data']);

    return MenuItemModel.fromJson(data);
  }

  // ==========================================
  // 4. CẬP NHẬT MÓN ĂN
  // ==========================================
  Future<MenuItemModel> updateMenuItem({
    required String id,
    required int categoryId,
    required String name,
    String? description,
    required double price,
    String? image,
  }) async {
    final response = await _dio.put(
      '/admin/menu-items/$id',
      data: {
        'categoryId': categoryId,
        'name': name,
        'description': description,
        'price': price,
        'image': image,
      },
    );

    final responseData = _toMap(response.data);
    final data = _toMap(responseData['data']);

    return MenuItemModel.fromJson(data);
  }

  // ==========================================
  // 5. XÓA MÓN ĂN
  // ==========================================
  Future<void> deleteMenuItem(String id) async {
    await _dio.delete('/admin/menu-items/$id');
  }

  // ==========================================
  // 6. CẬP NHẬT TRẠNG THÁI KINH DOANH
  // ==========================================
  Future<MenuItemModel> updateMenuItemStatus({
    required String id,
    required bool status,
  }) async {
    final response = await _dio.patch(
      '/admin/menu-items/$id/status',
      data: {'status': status},
    );

    final responseData = _toMap(response.data);
    final data = _toMap(responseData['data']);

    return MenuItemModel.fromJson(data);
  }

  // ==========================================
  // HÀM HỖ TRỢ CHUYỂN JSON SANG MAP
  // ==========================================
  Map<String, dynamic> _toMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return {};
  }
}
