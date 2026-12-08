class ApiConstants {
  ApiConstants._();

  // Địa chỉ Backend chạy trên máy tính hiện tại
  static const String baseUrl = 'http://localhost:3000/api';

  // API đăng nhập Admin
  static const String adminLogin = '/admin/auth/login';

  // API lấy thông tin Admin đang đăng nhập
  static const String adminMe = '/admin/auth/me';
}
