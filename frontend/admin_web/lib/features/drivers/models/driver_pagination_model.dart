class DriverPaginationModel {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const DriverPaginationModel({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory DriverPaginationModel.fromJson(Map<String, dynamic> json) {
    return DriverPaginationModel(
      total: int.tryParse(json['total']?.toString() ?? '') ?? 0,
      page: int.tryParse(json['page']?.toString() ?? '') ?? 1,
      limit: int.tryParse(json['limit']?.toString() ?? '') ?? 10,
      totalPages: int.tryParse(json['total_pages']?.toString() ?? '') ?? 1,
    );
  }
}
