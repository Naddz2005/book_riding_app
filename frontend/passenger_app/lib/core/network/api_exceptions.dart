import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException({required this.message, this.statusCode});

  factory ApiException.fromDioException(DioException error) {
    final response = error.response;
    final data = response?.data;

    if (data is Map<String, dynamic>) {
      return ApiException(
        message: data['message']?.toString() ?? 'Đã xảy ra lỗi từ máy chủ.',
        statusCode: response?.statusCode,
      );
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(message: 'Kết nối quá thời gian chờ.');

      case DioExceptionType.connectionError:
        return const ApiException(message: 'Không thể kết nối đến máy chủ.');

      case DioExceptionType.badResponse:
        return ApiException(
          message: 'Máy chủ trả về lỗi.',
          statusCode: response?.statusCode,
        );

      case DioExceptionType.cancel:
        return const ApiException(message: 'Yêu cầu đã bị hủy.');

      case DioExceptionType.badCertificate:
        return const ApiException(message: 'Chứng chỉ bảo mật không hợp lệ.');

      case DioExceptionType.unknown:
        return const ApiException(message: 'Đã xảy ra lỗi không xác định.');
    }
  }

  @override
  String toString() => message;
}
