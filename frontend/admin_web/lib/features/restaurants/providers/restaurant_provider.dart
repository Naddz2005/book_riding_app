import 'package:flutter/foundation.dart';

import '../models/restaurant_model.dart';
import '../models/restaurant_pagination_model.dart';
import '../services/restaurant_service.dart';

class RestaurantProvider extends ChangeNotifier {
  final RestaurantService _restaurantService = RestaurantService();

  // =====================================================
  // 1. STATE
  // =====================================================

  List<RestaurantModel> _restaurants = [];

  RestaurantPaginationModel? _pagination;

  RestaurantModel? _selectedRestaurant;

  bool _isLoading = false;
  bool _isDetailLoading = false;
  bool _isSubmitting = false;

  String? _errorMessage;
  String? _detailErrorMessage;
  String? _successMessage;

  String _keyword = '';
  String _statusFilter = 'ALL';

  int _currentPage = 1;
  final int _limit = 10;

  // =====================================================
  // 2. GETTERS
  // =====================================================

  List<RestaurantModel> get restaurants => _restaurants;

  RestaurantPaginationModel? get pagination => _pagination;

  RestaurantModel? get selectedRestaurant => _selectedRestaurant;

  bool get isLoading => _isLoading;

  bool get isDetailLoading => _isDetailLoading;

  bool get isSubmitting => _isSubmitting;

  String? get errorMessage => _errorMessage;

  String? get detailErrorMessage => _detailErrorMessage;

  String? get successMessage => _successMessage;

  String get keyword => _keyword;

  String get statusFilter => _statusFilter;

  int get currentPage => _currentPage;

  int get totalPages => _pagination?.totalPages ?? 1;

  int get totalRestaurants => _pagination?.total ?? 0;

  bool get hasPreviousPage => _currentPage > 1;

  bool get hasNextPage => _currentPage < totalPages;

  // =====================================================
  // 3. THỐNG KÊ TRÊN DỮ LIỆU TRANG HIỆN TẠI
  // =====================================================

  int get openCount => _restaurants.where((e) => e.trangThai == 'OPEN').length;

  int get closedCount =>
      _restaurants.where((e) => e.trangThai == 'CLOSED').length;

  int get inactiveCount =>
      _restaurants.where((e) => e.trangThai == 'INACTIVE').length;

  // =====================================================
  // 4. TẢI DANH SÁCH NHÀ HÀNG
  // =====================================================

  Future<void> fetchRestaurants({int? page}) async {
    if (_isLoading) return;

    if (page != null) {
      _currentPage = page;
    }

    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;

    notifyListeners();

    try {
      final result = await _restaurantService.getRestaurants(
        keyword: _keyword.trim().isEmpty ? null : _keyword.trim(),
        status: _statusFilter == 'ALL' ? null : _statusFilter,
        page: _currentPage,
        limit: _limit,
      );

      _restaurants = result['restaurants'] as List<RestaurantModel>;

      _pagination = result['pagination'] as RestaurantPaginationModel;

      // Đồng bộ lại số trang nếu dữ liệu thay đổi.
      _currentPage = _pagination!.page;
    } catch (e) {
      _errorMessage = _getErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // =====================================================
  // 5. LÀM MỚI DANH SÁCH
  // =====================================================

  Future<void> refreshRestaurants() async {
    await fetchRestaurants(page: _currentPage);
  }

  // =====================================================
  // 6. TÌM KIẾM NHÀ HÀNG
  // =====================================================

  Future<void> searchRestaurants(String value) async {
    _keyword = value.trim();
    await fetchRestaurants(page: 1);
  }

  // =====================================================
  // 7. LỌC THEO TRẠNG THÁI
  // =====================================================

  Future<void> setStatusFilter(String status) async {
    _statusFilter = status;
    await fetchRestaurants(page: 1);
  }

  // =====================================================
  // 8. XÓA BỘ LỌC
  // =====================================================

  Future<void> clearFilters() async {
    _keyword = '';
    _statusFilter = 'ALL';

    await fetchRestaurants(page: 1);
  }

  // =====================================================
  // 9. PHÂN TRANG
  // =====================================================

  Future<void> goToPage(int page) async {
    if (page < 1 || page > totalPages || page == _currentPage) {
      return;
    }

    await fetchRestaurants(page: page);
  }

  Future<void> nextPage() async {
    if (hasNextPage) {
      await goToPage(_currentPage + 1);
    }
  }

  Future<void> previousPage() async {
    if (hasPreviousPage) {
      await goToPage(_currentPage - 1);
    }
  }

  // =====================================================
  // 10. XEM CHI TIẾT NHÀ HÀNG
  // =====================================================

  Future<void> fetchRestaurantDetail(String id) async {
    _isDetailLoading = true;
    _detailErrorMessage = null;
    _selectedRestaurant = null;

    notifyListeners();

    try {
      _selectedRestaurant = await _restaurantService.getRestaurantDetail(id);
    } catch (e) {
      _detailErrorMessage = _getErrorMessage(e);
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }

  // =====================================================
  // 11. XÓA THÔNG TIN CHI TIẾT
  // =====================================================

  void clearSelectedRestaurant() {
    _selectedRestaurant = null;
    _detailErrorMessage = null;

    notifyListeners();
  }

  // =====================================================
  // 12. CẬP NHẬT TRẠNG THÁI NHÀ HÀNG
  // =====================================================

  Future<bool> updateRestaurantStatus({
    required String id,
    required String status,
  }) async {
    if (_isSubmitting) return false;

    _isSubmitting = true;
    _errorMessage = null;
    _successMessage = null;

    notifyListeners();

    try {
      await _restaurantService.updateRestaurantStatus(id: id, status: status);

      _successMessage = 'Cập nhật trạng thái nhà hàng thành công.';

      // Tải lại danh sách.
      await fetchRestaurants(page: _currentPage);

      // Nếu đang xem chi tiết nhà hàng này thì tải lại chi tiết.
      if (_selectedRestaurant?.nhaHangId.toString() == id) {
        await fetchRestaurantDetail(id);
      }

      return true;
    } catch (e) {
      _errorMessage = _getErrorMessage(e);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // =====================================================
  // 13. XÓA THÔNG BÁO
  // =====================================================

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;

    notifyListeners();
  }

  // =====================================================
  // 14. XỬ LÝ THÔNG BÁO LỖI
  // =====================================================

  String _getErrorMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}
