class FoodCategoryPaginationModel {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  FoodCategoryPaginationModel({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory FoodCategoryPaginationModel.fromJson(Map<String, dynamic> json) {
    return FoodCategoryPaginationModel(
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 10,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}
