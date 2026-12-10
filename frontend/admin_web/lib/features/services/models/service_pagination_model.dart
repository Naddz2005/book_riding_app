class ServicePaginationModel {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const ServicePaginationModel({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory ServicePaginationModel.fromJson(Map<String, dynamic> json) {
    return ServicePaginationModel(
      total: _toInt(json['total']),
      page: _toInt(json['page']),
      limit: _toInt(json['limit']),
      totalPages: _toInt(json['total_pages']),
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }
}
