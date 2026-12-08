import 'admin_model.dart';

class AdminAuthResponse {
  final String token;
  final AdminModel admin;

  const AdminAuthResponse({required this.token, required this.admin});

  factory AdminAuthResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];

    if (data is! Map) {
      throw const FormatException('Dữ liệu đăng nhập không hợp lệ.');
    }

    final dataMap = Map<String, dynamic>.from(data);

    if (dataMap['token'] is! String || dataMap['admin'] is! Map) {
      throw const FormatException('Thiếu token hoặc thông tin Admin.');
    }

    return AdminAuthResponse(
      token: dataMap['token'] as String,
      admin: AdminModel.fromJson(Map<String, dynamic>.from(dataMap['admin'])),
    );
  }
}
