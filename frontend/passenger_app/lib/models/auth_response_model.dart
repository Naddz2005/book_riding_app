import 'passenger_model.dart';

class AuthResponseModel {
  final bool success;
  final String message;
  final String token;
  final PassengerModel passenger;

  const AuthResponseModel({
    required this.success,
    required this.message,
    required this.token,
    required this.passenger,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final data = Map<String, dynamic>.from(json['data'] as Map);

    return AuthResponseModel(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      token: data['token']?.toString() ?? '',
      passenger: PassengerModel.fromJson(
        Map<String, dynamic>.from(data['passenger'] as Map),
      ),
    );
  }
}
