class DriverModel {
  final String taiXeId;
  final String taiKhoanId;
  final String hoTen;
  final String soGiayPhepLaiXe;
  final String trangThaiHoSo;
  final bool dangOnline;
  final bool dangNhanChuyen;
  final int tongChuyenThanhCong;
  final double diemDanhGia;
  final DateTime? ngayTao;
  final DateTime? ngayTaoTaiKhoan;
  final String tenDangNhap;
  final String soDienThoai;
  final String? email;
  final String trangThaiTaiKhoan;

  const DriverModel({
    required this.taiXeId,
    required this.taiKhoanId,
    required this.hoTen,
    required this.soGiayPhepLaiXe,
    required this.trangThaiHoSo,
    required this.dangOnline,
    required this.dangNhanChuyen,
    required this.tongChuyenThanhCong,
    required this.diemDanhGia,
    required this.ngayTao,
    required this.tenDangNhap,
    required this.soDienThoai,
    required this.email,
    required this.trangThaiTaiKhoan,
    this.ngayTaoTaiKhoan,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      taiXeId: json['tai_xe_id']?.toString() ?? '',
      taiKhoanId: json['tai_khoan_id']?.toString() ?? '',
      hoTen: json['ho_ten']?.toString() ?? '',
      soGiayPhepLaiXe: json['so_giay_phep_lai_xe']?.toString() ?? '',
      trangThaiHoSo: json['trang_thai_ho_so']?.toString() ?? '',
      dangOnline: json['dang_online'] == true,
      dangNhanChuyen: json['dang_nhan_chuyen'] == true,
      tongChuyenThanhCong:
          int.tryParse(json['tong_chuyen_thanh_cong']?.toString() ?? '') ?? 0,
      diemDanhGia:
          double.tryParse(json['diem_danh_gia']?.toString() ?? '') ?? 0,
      ngayTao: DateTime.tryParse(json['ngay_tao']?.toString() ?? ''),
      ngayTaoTaiKhoan: DateTime.tryParse(
        json['ngay_tao_tai_khoan']?.toString() ?? '',
      ),
      tenDangNhap: json['ten_dang_nhap']?.toString() ?? '',
      soDienThoai: json['so_dien_thoai']?.toString() ?? '',
      email: json['email']?.toString(),
      trangThaiTaiKhoan: json['trang_thai_tai_khoan']?.toString() ?? '',
    );
  }
}
