class MenuItemPaginationModel {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  MenuItemPaginationModel({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory MenuItemPaginationModel.fromJson(Map<String, dynamic> json) {
    return MenuItemPaginationModel(
      total: int.tryParse(json['total']?.toString() ?? '') ?? 0,

      page: int.tryParse(json['page']?.toString() ?? '') ?? 1,

      limit: int.tryParse(json['limit']?.toString() ?? '') ?? 10,

      totalPages: int.tryParse(json['totalPages']?.toString() ?? '') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'page': page,
      'limit': limit,
      'totalPages': totalPages,
    };
  }

  bool get hasNextPage => page < totalPages;

  bool get hasPreviousPage => page > 1;
}
