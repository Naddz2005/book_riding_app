class OrderPaymentModel {
  final String thanhToanId;
  final String phuongThuc;
  final double soTien;
  final String trangThai;
  final String? maGiaoDichNgoai;
  final DateTime? thoiGianThanhToan;
  final DateTime? ngayTao;

  OrderPaymentModel({
    required this.thanhToanId,
    required this.phuongThuc,
    required this.soTien,
    required this.trangThai,
    this.maGiaoDichNgoai,
    this.thoiGianThanhToan,
    this.ngayTao,
  });

  factory OrderPaymentModel.fromJson(Map<String, dynamic> json) {
    return OrderPaymentModel(
      thanhToanId: json['thanh_toan_id']?.toString() ?? '',
      phuongThuc: json['phuong_thuc'] ?? '',
      soTien: double.tryParse(json['so_tien']?.toString() ?? '') ?? 0,
      trangThai: json['trang_thai'] ?? '',
      maGiaoDichNgoai: json['ma_giao_dich_ngoai']?.toString(),
      thoiGianThanhToan: _parseDate(json['thoi_gian_thanh_toan']),
      ngayTao: _parseDate(json['ngay_tao']),
    );
  }
}

class OrderModel {
  final String donDichVuId;
  final String maDon;
  final String trangThai;

  final String khachHangId;
  final String? tenKhachHang;
  final String? sdtKhachHang;
  final String? emailKhachHang;

  final String? taiXeId;
  final String? tenTaiXe;
  final String? sdtTaiXe;

  final String loaiDichVuId;
  final String maDichVu;
  final String tenDichVu;

  final String? diaChiDon;
  final String? diaChiDen;
  final double? khoangCachKm;

  final double giaCoBan;
  final double giaMoiKm;
  final double phiDichVu;
  final double tongTien;

  final String? nguoiHuyId;
  final String? lyDoHuy;
  final DateTime? thoiGianHuy;

  final DateTime? thoiGianDat;
  final DateTime? thoiGianNhan;
  final DateTime? thoiGianBatDau;
  final DateTime? thoiGianHoanThanh;

  final String? nhaHangId;
  final double? tamTinhFood;
  final String? trangThaiNhaHang;

  final List<OrderPaymentModel> thanhToan;

  OrderModel({
    required this.donDichVuId,
    required this.maDon,
    required this.trangThai,
    required this.khachHangId,
    this.tenKhachHang,
    this.sdtKhachHang,
    this.emailKhachHang,
    this.taiXeId,
    this.tenTaiXe,
    this.sdtTaiXe,
    required this.loaiDichVuId,
    required this.maDichVu,
    required this.tenDichVu,
    this.diaChiDon,
    this.diaChiDen,
    this.khoangCachKm,
    required this.giaCoBan,
    required this.giaMoiKm,
    required this.phiDichVu,
    required this.tongTien,
    this.nguoiHuyId,
    this.lyDoHuy,
    this.thoiGianHuy,
    this.thoiGianDat,
    this.thoiGianNhan,
    this.thoiGianBatDau,
    this.thoiGianHoanThanh,
    this.nhaHangId,
    this.tamTinhFood,
    this.trangThaiNhaHang,
    required this.thanhToan,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final payments = json['thanh_toan'] as List? ?? [];

    return OrderModel(
      donDichVuId: json['don_dich_vu_id']?.toString() ?? '',
      maDon: json['ma_don'] ?? '',
      trangThai: json['trang_thai'] ?? '',

      khachHangId: json['khach_hang_id']?.toString() ?? '',
      tenKhachHang: json['ten_khach_hang'],
      sdtKhachHang: json['sdt_khach_hang'],
      emailKhachHang: json['email_khach_hang'],

      taiXeId: json['tai_xe_id']?.toString(),
      tenTaiXe: json['ten_tai_xe'],
      sdtTaiXe: json['sdt_tai_xe'],

      loaiDichVuId: json['loai_dich_vu_id']?.toString() ?? '',
      maDichVu: json['ma_dich_vu'] ?? '',
      tenDichVu: json['ten_dich_vu'] ?? '',

      diaChiDon: json['dia_chi_don'],
      diaChiDen: json['dia_chi_den'],
      khoangCachKm: _parseDouble(json['khoang_cach_km']),

      giaCoBan: _parseDouble(json['gia_co_ban']) ?? 0,
      giaMoiKm: _parseDouble(json['gia_moi_km']) ?? 0,
      phiDichVu: _parseDouble(json['phi_dich_vu']) ?? 0,
      tongTien: _parseDouble(json['tong_tien']) ?? 0,

      nguoiHuyId: json['nguoi_huy_id']?.toString(),
      lyDoHuy: json['ly_do_huy'],
      thoiGianHuy: _parseDate(json['thoi_gian_huy']),

      thoiGianDat: _parseDate(json['thoi_gian_dat']),
      thoiGianNhan: _parseDate(json['thoi_gian_nhan']),
      thoiGianBatDau: _parseDate(json['thoi_gian_bat_dau']),
      thoiGianHoanThanh: _parseDate(json['thoi_gian_hoan_thanh']),

      nhaHangId: json['nha_hang_id']?.toString(),
      tamTinhFood: _parseDouble(json['tam_tinh_food']),
      trangThaiNhaHang: json['trang_thai_nha_hang'],

      thanhToan: payments
          .map(
            (item) =>
                OrderPaymentModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }
}

double? _parseDouble(dynamic value) {
  if (value == null) return null;
  return double.tryParse(value.toString());
}

DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}
