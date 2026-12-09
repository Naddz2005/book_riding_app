class CustomerModel {
  final String khachHangId;
  final String taiKhoanId;
  final String hoTen;
  final DateTime? ngaySinh;
  final String? gioiTinh;
  final String? anhDaiDien;
  final DateTime? ngayTaoHoSo;
  final String tenDangNhap;
  final String? email;
  final String soDienThoai;
  final String trangThai;
  final DateTime? ngayTaoTaiKhoan;

  const CustomerModel({
    required this.khachHangId,
    required this.taiKhoanId,
    required this.hoTen,
    this.ngaySinh,
    this.gioiTinh,
    this.anhDaiDien,
    this.ngayTaoHoSo,
    required this.tenDangNhap,
    this.email,
    required this.soDienThoai,
    required this.trangThai,
    this.ngayTaoTaiKhoan,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      khachHangId: json['khach_hang_id']?.toString() ?? '',
      taiKhoanId: json['tai_khoan_id']?.toString() ?? '',
      hoTen: json['ho_ten']?.toString() ?? '',
      ngaySinh: DateTime.tryParse(json['ngay_sinh']?.toString() ?? ''),
      gioiTinh: json['gioi_tinh']?.toString(),
      anhDaiDien: json['anh_dai_dien']?.toString(),
      ngayTaoHoSo: DateTime.tryParse(json['ngay_tao_ho_so']?.toString() ?? ''),
      tenDangNhap: json['ten_dang_nhap']?.toString() ?? '',
      email: json['email']?.toString(),
      soDienThoai: json['so_dien_thoai']?.toString() ?? '',
      trangThai: json['trang_thai']?.toString() ?? '',
      ngayTaoTaiKhoan: DateTime.tryParse(
        json['ngay_tao_tai_khoan']?.toString() ?? '',
      ),
    );
  }
}
