class FoodCategoryModel {
  final int danhMucMonAnId;
  final int nhaHangId;
  final String? tenNhaHang;
  final String tenDanhMuc;
  final String? moTa;
  final bool dangHoatDong;
  final int soLuongMonAn;

  FoodCategoryModel({
    required this.danhMucMonAnId,
    required this.nhaHangId,
    this.tenNhaHang,
    required this.tenDanhMuc,
    this.moTa,
    required this.dangHoatDong,
    required this.soLuongMonAn,
  });

  factory FoodCategoryModel.fromJson(Map<String, dynamic> json) {
    return FoodCategoryModel(
      danhMucMonAnId:
          int.tryParse(json['danh_muc_mon_an_id']?.toString() ?? '') ?? 0,
      nhaHangId: int.tryParse(json['nha_hang_id']?.toString() ?? '') ?? 0,
      tenNhaHang: json['ten_nha_hang']?.toString(),
      tenDanhMuc: json['ten_danh_muc']?.toString() ?? '',
      moTa: json['mo_ta']?.toString(),
      dangHoatDong:
          json['dang_hoat_dong'] == true ||
          json['dang_hoat_dong']?.toString() == 'true',
      soLuongMonAn:
          int.tryParse(json['so_luong_mon_an']?.toString() ?? '') ?? 0,
    );
  }

  bool get coTheXoa => soLuongMonAn == 0;

  String get trangThaiHienThi =>
      dangHoatDong ? 'Đang hoạt động' : 'Ngừng hoạt động';
}
