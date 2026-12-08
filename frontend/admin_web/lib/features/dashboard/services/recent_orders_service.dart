import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/dashboard_order_model.dart';

class RecentOrdersService {
  final Dio _dio = ApiClient.dio;

  Future<List<DashboardOrderModel>> getRecentOrders() async {
    try {
      final response = await _dio.get(
        '/admin/orders',
        queryParameters: {'page': 1, 'limit': 5},
      );

      if (response.data is! Map) {
        throw Exception('Dữ liệu đơn hàng không hợp lệ.');
      }

      final json = Map<String, dynamic>.from(response.data);
      final data = json['data'];

      if (json['success'] != true || data is! Map) {
        throw Exception(json['message'] ?? 'Không thể tải danh sách đơn hàng.');
      }

      final orders = data['orders'];

      if (orders is! List) {
        throw Exception('Danh sách đơn hàng không hợp lệ.');
      }

      return orders
          .whereType<Map>()
          .map(
            (item) =>
                DashboardOrderModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } on DioException catch (e) {
      final responseData = e.response?.data;

      if (responseData is Map && responseData['message'] != null) {
        throw Exception(responseData['message'].toString());
      }

      if (e.response == null) {
        throw Exception('Không thể kết nối Backend.');
      }

      throw Exception('Không thể tải danh sách đơn hàng.');
    }
  }
}
