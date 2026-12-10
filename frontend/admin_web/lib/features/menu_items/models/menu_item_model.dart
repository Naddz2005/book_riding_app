class MenuItemModel {
  final int monAnId;
  final int danhMucMonAnId;

  final String? tenDanhMuc;
  final String? tenNhaHang;

  final String tenMonAn;
  final String? moTa;
  final double gia;
  final String? hinhAnh;
  final bool dangKinhDoanh;

  MenuItemModel({
    required this.monAnId,
    required this.danhMucMonAnId,
    this.tenDanhMuc,
    this.tenNhaHang,
    required this.tenMonAn,
    this.moTa,
    required this.gia,
    this.hinhAnh,
    required this.dangKinhDoanh,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      monAnId: int.tryParse(json['mon_an_id']?.toString() ?? '') ?? 0,

      danhMucMonAnId:
          int.tryParse(json['danh_muc_mon_an_id']?.toString() ?? '') ?? 0,

      tenDanhMuc: json['ten_danh_muc']?.toString(),
      tenNhaHang: json['ten_nha_hang']?.toString(),

      tenMonAn: json['ten_mon_an']?.toString() ?? '',
      moTa: json['mo_ta']?.toString(),

      gia: double.tryParse(json['gia']?.toString() ?? '') ?? 0.0,

      hinhAnh: json['hinh_anh']?.toString(),

      dangKinhDoanh:
          json['dang_kinh_doanh'] == true ||
          json['dang_kinh_doanh']?.toString() == 'true',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mon_an_id': monAnId,
      'danh_muc_mon_an_id': danhMucMonAnId,
      'ten_danh_muc': tenDanhMuc,
      'ten_nha_hang': tenNhaHang,
      'ten_mon_an': tenMonAn,
      'mo_ta': moTa,
      'gia': gia,
      'hinh_anh': hinhAnh,
      'dang_kinh_doanh': dangKinhDoanh,
    };
  }

  String get trangThaiHienThi {
    return dangKinhDoanh ? 'Đang kinh doanh' : 'Ngừng kinh doanh';
  }

  String get giaHienThi {
    return '${gia.toStringAsFixed(0)} đ';
  }
}
