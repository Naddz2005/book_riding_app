class DashboardOrderModel {
  final String orderId;
  final String orderCode;
  final String customerName;
  final String driverName;
  final String serviceCode;
  final String serviceName;
  final String status;
  final double totalAmount;
  final DateTime? createdAt;

  const DashboardOrderModel({
    required this.orderId,
    required this.orderCode,
    required this.customerName,
    required this.driverName,
    required this.serviceCode,
    required this.serviceName,
    required this.status,
    required this.totalAmount,
    this.createdAt,
  });

  factory DashboardOrderModel.fromJson(Map<String, dynamic> json) {
    String readText(List<String> keys, {String fallback = '—'}) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString();
        }
      }
      return fallback;
    }

    final rawAmount =
        json['tong_tien'] ?? json['total_amount'] ?? json['total'];

    final rawDate =
        json['thoi_gian_dat'] ?? json['created_at'] ?? json['createdAt'];

    final serviceCode = readText(['ma_dich_vu', 'service_code', 'serviceCode']);

    return DashboardOrderModel(
      orderId: readText(['don_dich_vu_id', 'order_id', 'id']),
      orderCode: readText(['ma_don', 'order_code', 'orderCode']),
      customerName: readText([
        'ten_khach_hang',
        'customer_name',
        'customerName',
      ]),
      driverName: readText(['ten_tai_xe', 'driver_name', 'driverName']),
      serviceCode: serviceCode,
      serviceName: readText([
        'ten_dich_vu',
        'service_name',
        'serviceName',
      ], fallback: serviceCode),
      status: readText(['trang_thai', 'status']),
      totalAmount: double.tryParse(rawAmount?.toString() ?? '') ?? 0,
      createdAt: rawDate == null ? null : DateTime.tryParse(rawDate.toString()),
    );
  }
}
