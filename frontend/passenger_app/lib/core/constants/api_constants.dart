class ApiConstants {
  ApiConstants._();

  // Backend deployed on Render
  static const String baseUrl = 'https://book-riding-app.onrender.com/api';

  // Passenger Authentication
  static const String register = '/passenger/auth/register';

  static const String login = '/passenger/auth/login';

  static const String me = '/passenger/auth/me';

  // Connection timeout
  static const Duration connectTimeout = Duration(seconds: 30);

  // Response timeout
  static const Duration receiveTimeout = Duration(seconds: 30);

  static const Duration sendTimeout = Duration(seconds: 30);
}
