class AccountModel {
  final String id;
  final String username;
  final String? email;
  final String phone;
  final String role;
  final String status;
  final DateTime? createdAt;

  const AccountModel({
    required this.id,
    required this.username,
    this.email,
    required this.phone,
    required this.role,
    required this.status,
    this.createdAt,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      id: json['tai_khoan_id'].toString(),
      username: json['ten_dang_nhap'] ?? '',
      email: json['email']?.toString(),
      phone: json['so_dien_thoai'] ?? '',
      role: json['vai_tro'] ?? '',
      status: json['trang_thai'] ?? '',
      createdAt: json['ngay_tao'] == null
          ? null
          : DateTime.tryParse(json['ngay_tao'].toString()),
    );
  }
}
