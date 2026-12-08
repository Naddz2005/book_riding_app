class DashboardOverviewModel {
  final int totalAccounts;
  final int totalCustomers;
  final int totalDrivers;
  final int onlineDrivers;
  final int totalOrders;
  final int completedOrders;
  final int cancelledOrders;
  final double totalRevenue;

  const DashboardOverviewModel({
    required this.totalAccounts,
    required this.totalCustomers,
    required this.totalDrivers,
    required this.onlineDrivers,
    required this.totalOrders,
    required this.completedOrders,
    required this.cancelledOrders,
    required this.totalRevenue,
  });

  factory DashboardOverviewModel.fromJson(Map<String, dynamic> json) {
    return DashboardOverviewModel(
      totalAccounts: _toInt(json['total_accounts']),
      totalCustomers: _toInt(json['total_customers']),
      totalDrivers: _toInt(json['total_drivers']),
      onlineDrivers: _toInt(json['online_drivers']),
      totalOrders: _toInt(json['total_orders']),
      completedOrders: _toInt(json['completed_orders']),
      cancelledOrders: _toInt(json['cancelled_orders']),
      totalRevenue: _toDouble(json['total_revenue']),
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    return int.tryParse(value.toString()) ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    return double.tryParse(value.toString()) ?? 0;
  }
}
