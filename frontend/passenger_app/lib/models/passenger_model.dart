class PassengerModel {
  final String taiKhoanId;
  final String tenDangNhap;
  final String? email;
  final String? soDienThoai;
  final String vaiTro;
  final String trangThai;
  final DateTime? ngayTaoTaiKhoan;

  final String khachHangId;
  final String? hoTen;
  final DateTime? ngaySinh;
  final String? gioiTinh;
  final String? anhDaiDien;
  final DateTime? ngayTaoHoSo;

  const PassengerModel({
    required this.taiKhoanId,
    required this.tenDangNhap,
    this.email,
    this.soDienThoai,
    required this.vaiTro,
    required this.trangThai,
    this.ngayTaoTaiKhoan,
    required this.khachHangId,
    this.hoTen,
    this.ngaySinh,
    this.gioiTinh,
    this.anhDaiDien,
    this.ngayTaoHoSo,
  });

  factory PassengerModel.fromJson(Map<String, dynamic> json) {
    return PassengerModel(
      taiKhoanId: json['tai_khoan_id']?.toString() ?? '',
      tenDangNhap: json['ten_dang_nhap']?.toString() ?? '',
      email: json['email']?.toString(),
      soDienThoai: json['so_dien_thoai']?.toString(),
      vaiTro: json['vai_tro']?.toString() ?? '',
      trangThai: json['trang_thai']?.toString() ?? '',
      ngayTaoTaiKhoan: _parseDate(json['ngay_tao_tai_khoan']),
      khachHangId: json['khach_hang_id']?.toString() ?? '',
      hoTen: json['ho_ten']?.toString(),
      ngaySinh: _parseDate(json['ngay_sinh']),
      gioiTinh: json['gioi_tinh']?.toString(),
      anhDaiDien: json['anh_dai_dien']?.toString(),
      ngayTaoHoSo: _parseDate(json['ngay_tao_ho_so']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
