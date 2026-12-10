class ServiceModel {
  final String loaiDichVuId;
  final String maDichVu;
  final String tenDichVu;
  final String? moTa;
  final double giaCoBan;
  final double giaMoiKm;
  final bool trangThai;
  final DateTime? ngayTao;

  const ServiceModel({
    required this.loaiDichVuId,
    required this.maDichVu,
    required this.tenDichVu,
    this.moTa,
    required this.giaCoBan,
    required this.giaMoiKm,
    required this.trangThai,
    this.ngayTao,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      loaiDichVuId: json['loai_dich_vu_id']?.toString() ?? '',
      maDichVu: json['ma_dich_vu']?.toString() ?? '',
      tenDichVu: json['ten_dich_vu']?.toString() ?? '',
      moTa: json['mo_ta']?.toString(),
      giaCoBan: _toDouble(json['gia_co_ban']),
      giaMoiKm: _toDouble(json['gia_moi_km']),
      trangThai: json['trang_thai'] == true,
      ngayTao: _toDate(json['ngay_tao']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
