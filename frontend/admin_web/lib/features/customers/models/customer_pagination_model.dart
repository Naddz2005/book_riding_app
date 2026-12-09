class CustomerPaginationModel {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const CustomerPaginationModel({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory CustomerPaginationModel.fromJson(Map<String, dynamic> json) {
    return CustomerPaginationModel(
      total: int.tryParse(json['total']?.toString() ?? '') ?? 0,
      page: int.tryParse(json['page']?.toString() ?? '') ?? 1,
      limit: int.tryParse(json['limit']?.toString() ?? '') ?? 10,
      totalPages: int.tryParse(json['total_pages']?.toString() ?? '') ?? 0,
    );
  }
}
