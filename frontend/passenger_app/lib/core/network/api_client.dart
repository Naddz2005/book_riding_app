import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../storage/secure_storage.dart';
import 'api_exceptions.dart';

import 'package:flutter/foundation.dart';

class ApiClient {
  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        sendTimeout: ApiConstants.sendTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _secureStorage.getToken();

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._internal();

  late final Dio _dio;

  final SecureStorage _secureStorage = SecureStorage();

  Dio get dio => _dio;

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<Response> post(String path, {dynamic data}) async {
    try {
      return await _dio.post(path, data: data);
    } on DioException catch (error) {
      debugPrint('========== API ERROR ==========');
      debugPrint('URL: ${error.requestOptions.uri}');
      debugPrint('METHOD: ${error.requestOptions.method}');
      debugPrint('STATUS CODE: ${error.response?.statusCode}');
      debugPrint('RESPONSE DATA: ${error.response?.data}');
      debugPrint('ERROR TYPE: ${error.type}');
      debugPrint('ERROR MESSAGE: ${error.message}');
      debugPrint('===============================');

      throw ApiException.fromDioException(error);
    }
  }

  Future<Response> put(String path, {dynamic data}) async {
    try {
      return await _dio.put(path, data: data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<Response> delete(String path, {dynamic data}) async {
    try {
      return await _dio.delete(path, data: data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }
}
