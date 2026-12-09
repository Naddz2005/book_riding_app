import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/customer_model.dart';
import '../models/customer_pagination_model.dart';

class CustomerService {
  final Dio _dio = ApiClient.dio;

  Future<Map<String, dynamic>> getCustomers({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/admin/customers',
        queryParameters: {'page': page, 'limit': limit},
      );

      final body = response.data;

      if (body is! Map || body['success'] != true) {
        throw Exception(
          body is Map
              ? body['message'] ?? 'Không thể tải danh sách khách hàng.'
              : 'Dữ liệu trả về không hợp lệ.',
        );
      }

      final data = Map<String, dynamic>.from(body['data'] as Map);
      final rawCustomers = data['customers'];

      if (rawCustomers is! List) {
        throw const FormatException(
          'Danh sách khách hàng không đúng định dạng.',
        );
      }

      final customers = rawCustomers.map((item) {
        return CustomerModel.fromJson(Map<String, dynamic>.from(item as Map));
      }).toList();

      final pagination = CustomerPaginationModel.fromJson(data);

      return {'customers': customers, 'pagination': pagination};
    } on DioException catch (e) {
      final data = e.response?.data;

      if (data is Map && data['message'] != null) {
        throw Exception(data['message'].toString());
      }

      if (e.response == null) {
        throw Exception(
          'Không thể kết nối máy chủ. Vui lòng kiểm tra Backend.',
        );
      }

      throw Exception('Không thể tải danh sách khách hàng.');
    }
  }

  Future<CustomerModel> getCustomerDetail(String customerId) async {
    try {
      final response = await _dio.get('/admin/customers/$customerId');

      final body = response.data;

      if (body is! Map || body['success'] != true) {
        throw Exception(
          body is Map
              ? body['message'] ?? 'Không thể tải thông tin khách hàng.'
              : 'Dữ liệu trả về không hợp lệ.',
        );
      }

      final data = Map<String, dynamic>.from(body['data'] as Map);
      final customerJson = Map<String, dynamic>.from(data['customer'] as Map);

      return CustomerModel.fromJson(customerJson);
    } on DioException catch (e) {
      final data = e.response?.data;

      if (data is Map && data['message'] != null) {
        throw Exception(data['message'].toString());
      }

      if (e.response == null) {
        throw Exception('Không thể kết nối máy chủ.');
      }

      throw Exception('Không thể tải thông tin khách hàng.');
    }
  }

  Future<String> lockCustomer(String customerId) {
    return _patchCustomerStatus(
      customerId,
      'lock',
      'Khóa tài khoản khách hàng thành công.',
    );
  }

  Future<String> unlockCustomer(String customerId) {
    return _patchCustomerStatus(
      customerId,
      'unlock',
      'Mở khóa tài khoản khách hàng thành công.',
    );
  }

  Future<String> _patchCustomerStatus(
    String customerId,
    String action,
    String defaultMessage,
  ) async {
    try {
      final response = await _dio.patch('/admin/customers/$customerId/$action');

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
      final data = e.response?.data;

      if (data is Map && data['message'] != null) {
        throw Exception(data['message'].toString());
      }

      if (e.response == null) {
        throw Exception('Không thể kết nối máy chủ.');
      }

      throw Exception('Không thể thực hiện thao tác.');
    }
  }
}
