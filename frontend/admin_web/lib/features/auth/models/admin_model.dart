class AdminModel {
  final String taiKhoanId;
  final String tenDangNhap;
  final String? email;
  final String soDienThoai;
  final String vaiTro;

  const AdminModel({
    required this.taiKhoanId,
    required this.tenDangNhap,
    this.email,
    required this.soDienThoai,
    required this.vaiTro,
  });

  // Chuyển JSON thành AdminModel
  factory AdminModel.fromJson(Map<String, dynamic> json) {
    return AdminModel(
      taiKhoanId: json['tai_khoan_id'].toString(),
      tenDangNhap: json['ten_dang_nhap'] ?? '',
      email: json['email'],
      soDienThoai: json['so_dien_thoai'] ?? '',
      vaiTro: json['vai_tro'] ?? '',
    );
  }

  // Chuyển AdminModel thành JSON
  Map<String, dynamic> toJson() {
    return {
      'tai_khoan_id': taiKhoanId,
      'ten_dang_nhap': tenDangNhap,
      'email': email,
      'so_dien_thoai': soDienThoai,
      'vai_tro': vaiTro,
    };
  }
}
