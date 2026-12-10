import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/order_model.dart';
import '../models/order_pagination_model.dart';

class OrderService {
  final Dio _dio = ApiClient.dio;

  // ==========================================
  // LẤY DANH SÁCH ĐƠN HÀNG
  // GET: /admin/orders?page=1&limit=5
  // ==========================================
  Future<Map<String, dynamic>> getOrders({int page = 1, int limit = 5}) async {
    try {
      final response = await _dio.get(
        '/admin/orders',
        queryParameters: {'page': page, 'limit': limit},
      );

      final body = response.data;

      if (body is! Map || body['success'] != true) {
        throw Exception(
          body is Map
              ? body['message'] ?? 'Không thể lấy danh sách đơn hàng.'
              : 'Dữ liệu trả về không hợp lệ.',
        );
      }

      final data = Map<String, dynamic>.from(body['data']);

      final List<dynamic> ordersJson = data['orders'] ?? [];

      final orders = ordersJson
          .map((item) => OrderModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();

      final pagination = OrderPaginationModel.fromJson(data);

      return {'orders': orders, 'pagination': pagination};
    } on DioException catch (e) {
      final responseData = e.response?.data;

      if (responseData is Map && responseData['message'] != null) {
        throw Exception(responseData['message'].toString());
      }

      if (e.response == null) {
        throw Exception(
          'Không thể kết nối đến máy chủ. Vui lòng kiểm tra Backend.',
        );
      }

      throw Exception('Không thể tải danh sách đơn hàng.');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Đã xảy ra lỗi khi tải danh sách đơn hàng.');
    }
  }

  // ==========================================
  // LẤY CHI TIẾT ĐƠN HÀNG
  // GET: /admin/orders/:id
  // ==========================================
  Future<OrderModel> getOrderDetail(String id) async {
    try {
      final response = await _dio.get('/admin/orders/$id');

      final body = response.data;

      if (body is! Map || body['success'] != true) {
        throw Exception(
          body is Map
              ? body['message'] ?? 'Không thể lấy thông tin đơn hàng.'
              : 'Dữ liệu trả về không hợp lệ.',
        );
      }

      final data = Map<String, dynamic>.from(body['data']);

      return OrderModel.fromJson(data);
    } on DioException catch (e) {
      final responseData = e.response?.data;

      if (responseData is Map && responseData['message'] != null) {
        throw Exception(responseData['message'].toString());
      }

      if (e.response == null) {
        throw Exception(
          'Không thể kết nối đến máy chủ. Vui lòng kiểm tra Backend.',
        );
      }

      throw Exception('Không thể tải thông tin đơn hàng.');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Đã xảy ra lỗi khi tải thông tin đơn hàng.');
    }
  }
}
