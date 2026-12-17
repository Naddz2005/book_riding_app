import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exceptions.dart';
import '../core/storage/secure_storage.dart';
import '../models/auth_response_model.dart';
import '../models/passenger_model.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient.instance;
  final SecureStorage _secureStorage = SecureStorage();

  // Đăng ký tài khoản
  Future<AuthResponseModel> register({
    required Map<String, dynamic> data,
  }) async {
    final response = await _apiClient.post(ApiConstants.register, data: data);

    final result = AuthResponseModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );

    if (!result.success || result.token.isEmpty) {
      throw ApiException(message: result.message);
    }

    await _secureStorage.saveToken(result.token);

    return result;
  }

  // Đăng nhập
  Future<AuthResponseModel> login({required Map<String, dynamic> data}) async {
    final response = await _apiClient.post(ApiConstants.login, data: data);

    final result = AuthResponseModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );

    if (!result.success || result.token.isEmpty) {
      throw ApiException(message: result.message);
    }

    await _secureStorage.saveToken(result.token);

    return result;
  }

  // Lấy thông tin hành khách hiện tại
  Future<PassengerModel> getMe() async {
    final response = await _apiClient.get(ApiConstants.me);

    final json = Map<String, dynamic>.from(response.data as Map);

    if (json['success'] != true) {
      throw ApiException(
        message:
            json['message']?.toString() ?? 'Không thể lấy thông tin tài khoản.',
      );
    }

    final data = Map<String, dynamic>.from(json['data'] as Map);

    return PassengerModel.fromJson(data);
  }

  // Cập nhật thông tin hồ sơ hành khách
  Future<PassengerModel> updateProfile({
    required Map<String, dynamic> data,
  }) async {
    final response = await _apiClient.put(ApiConstants.me, data: data);

    final json = Map<String, dynamic>.from(response.data as Map);

    if (json['success'] != true) {
      throw ApiException(
        message:
            json['message']?.toString() ??
            'Không thể cập nhật thông tin hồ sơ.',
      );
    }

    final resultData = Map<String, dynamic>.from(json['data'] as Map);

    return PassengerModel.fromJson(resultData);
  }

  // Đăng xuất
  Future<void> logout() async {
    await _secureStorage.deleteToken();
  }
}
