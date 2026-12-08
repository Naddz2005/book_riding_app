class AccountPaginationModel {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const AccountPaginationModel({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory AccountPaginationModel.fromJson(Map<String, dynamic> json) {
    return AccountPaginationModel(
      page: _toInt(json['page']),
      limit: _toInt(json['limit']),
      total: _toInt(json['total']),
      totalPages: _toInt(json['totalPages']),
    );
  }

  static int _toInt(dynamic value) {
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
