class RestaurantModel {
  final int nhaHangId;
  final String tenNhaHang;
  final String? moTa;
  final String? diaChi;
  final String? soDienThoai;
  final String? anhDaiDien;
  final double diemDanhGia;
  final String trangThai;
  final DateTime? ngayTao;

  // Tọa độ được trả về trong API chi tiết (nếu có).
  final double? latitude;
  final double? longitude;

  RestaurantModel({
    required this.nhaHangId,
    required this.tenNhaHang,
    this.moTa,
    this.diaChi,
    this.soDienThoai,
    this.anhDaiDien,
    required this.diemDanhGia,
    required this.trangThai,
    this.ngayTao,
    this.latitude,
    this.longitude,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      nhaHangId: int.tryParse(json['nha_hang_id']?.toString() ?? '') ?? 0,
      tenNhaHang: json['ten_nha_hang']?.toString() ?? '',
      moTa: json['mo_ta']?.toString(),
      diaChi: json['dia_chi']?.toString(),
      soDienThoai: json['so_dien_thoai']?.toString(),
      anhDaiDien: json['anh_dai_dien']?.toString(),
      diemDanhGia:
          double.tryParse(json['diem_danh_gia']?.toString() ?? '') ?? 0,
      trangThai: json['trang_thai']?.toString() ?? 'INACTIVE',
      ngayTao: json['ngay_tao'] != null
          ? DateTime.tryParse(json['ngay_tao'].toString())
          : null,
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longitude: double.tryParse(json['longitude']?.toString() ?? ''),
    );
  }

  bool get isOpen => trangThai == 'OPEN';
  bool get isClosed => trangThai == 'CLOSED';
  bool get isInactive => trangThai == 'INACTIVE';

  String get trangThaiHienThi {
    switch (trangThai) {
      case 'OPEN':
        return 'Đang hoạt động';
      case 'CLOSED':
        return 'Đã đóng cửa';
      case 'INACTIVE':
        return 'Ngừng hoạt động';
      default:
        return 'Không xác định';
    }
  }
}
