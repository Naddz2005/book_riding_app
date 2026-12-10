import 'package:flutter/material.dart';

import '../models/food_category_model.dart';
import '../models/food_category_pagination_model.dart';
import '../services/food_category_service.dart';

class FoodCategoryProvider extends ChangeNotifier {
  final FoodCategoryService _service = FoodCategoryService();

  // ==========================================
  // 1. STATE - DỮ LIỆU
  // ==========================================

  List<FoodCategoryModel> _categories = [];

  FoodCategoryModel? _selectedCategory;

  FoodCategoryPaginationModel? _pagination;

  List<FoodCategoryModel> get categories => _categories;

  FoodCategoryModel? get selectedCategory => _selectedCategory;

  FoodCategoryPaginationModel? get pagination => _pagination;

  // ==========================================
  // 2. STATE - LOADING
  // ==========================================

  bool _isLoading = false;
  bool _isDetailLoading = false;
  bool _isSubmitting = false;
  bool _isDeleting = false;
  bool _isUpdatingStatus = false;

  bool get isLoading => _isLoading;

  bool get isDetailLoading => _isDetailLoading;

  bool get isSubmitting => _isSubmitting;

  bool get isDeleting => _isDeleting;

  bool get isUpdatingStatus => _isUpdatingStatus;

  // ==========================================
  // 3. STATE - ERROR VÀ SUCCESS
  // ==========================================

  String? _errorMessage;
  String? _successMessage;

  String? get errorMessage => _errorMessage;

  String? get successMessage => _successMessage;

  // ==========================================
  // 4. STATE - TÌM KIẾM VÀ BỘ LỌC
  // ==========================================

  String _keyword = '';

  int? _restaurantId;

  // null: tất cả
  // 'true': đang hoạt động
  // 'false': ngừng hoạt động
  String? _status;

  String get keyword => _keyword;

  int? get restaurantId => _restaurantId;

  String? get status => _status;

  // ==========================================
  // 5. STATE - PHÂN TRANG
  // ==========================================

  int _currentPage = 1;

  int _limit = 10;

  int get currentPage => _currentPage;

  int get limit => _limit;

  int get total => _pagination?.total ?? 0;

  int get totalPages => _pagination?.totalPages ?? 1;

  // ==========================================
  // 6. THỐNG KÊ TRÊN DỮ LIỆU ĐANG TẢI
  // ==========================================

  int get activeCount => _categories.where((item) => item.dangHoatDong).length;

  int get inactiveCount =>
      _categories.where((item) => !item.dangHoatDong).length;

  int get deletableCount => _categories.where((item) => item.coTheXoa).length;

  // ==========================================
  // 7. HÀM HỖ TRỢ
  // ==========================================

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void _clearMessages() {
    _errorMessage = null;
    _successMessage = null;
  }

  // ==========================================
  // 8. LẤY DANH SÁCH DANH MỤC
  // ==========================================

  Future<void> fetchCategories({bool preserveMessages = false}) async {
    _isLoading = true;
    _errorMessage = null;

    if (!preserveMessages) {
      _successMessage = null;
    }

    notifyListeners();

    try {
      final result = await _service.getCategories(
        restaurantId: _restaurantId,
        keyword: _keyword,
        status: _status,
        page: _currentPage,
        limit: _limit,
      );

      _categories = result['categories'] as List<FoodCategoryModel>;

      _pagination = result['pagination'] as FoodCategoryPaginationModel;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  // ==========================================
  // 9. LÀM MỚI DANH SÁCH
  // ==========================================

  Future<void> refreshCategories() async {
    await fetchCategories();
  }

  // ==========================================
  // 10. TÌM KIẾM DANH MỤC
  // ==========================================

  Future<void> searchCategories(String value) async {
    _keyword = value.trim();
    _currentPage = 1;

    await fetchCategories();
  }

  // ==========================================
  // 11. LỌC THEO NHÀ HÀNG
  // ==========================================

  Future<void> filterByRestaurant(int? id) async {
    _restaurantId = id;
    _currentPage = 1;

    await fetchCategories();
  }

  // ==========================================
  // 12. LỌC THEO TRẠNG THÁI
  // ==========================================

  Future<void> filterByStatus(String? value) async {
    _status = value;
    _currentPage = 1;

    await fetchCategories();
  }

  // ==========================================
  // 13. XÓA TOÀN BỘ BỘ LỌC
  // ==========================================

  Future<void> clearFilters() async {
    _keyword = '';
    _restaurantId = null;
    _status = null;
    _currentPage = 1;

    await fetchCategories();
  }

  // ==========================================
  // 14. CHUYỂN TRANG
  // ==========================================

  Future<void> goToPage(int page) async {
    if (page < 1 || page > totalPages || page == _currentPage) {
      return;
    }

    _currentPage = page;

    await fetchCategories();
  }

  // ==========================================
  // 15. THAY ĐỔI SỐ DÒNG MỖI TRANG
  // ==========================================

  Future<void> changeLimit(int value) async {
    if (value <= 0 || value == _limit) {
      return;
    }

    _limit = value;
    _currentPage = 1;

    await fetchCategories();
  }

  // ==========================================
  // 16. LẤY CHI TIẾT DANH MỤC
  // ==========================================

  Future<bool> fetchCategoryDetail(String id) async {
    _isDetailLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      _selectedCategory = await _service.getCategoryDetail(id);

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');

      return false;
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }

  // ==========================================
  // 17. XÓA DANH MỤC ĐANG CHỌN
  // ==========================================

  void clearSelectedCategory() {
    _selectedCategory = null;
    notifyListeners();
  }

  // ==========================================
  // 18. THÊM DANH MỤC
  // ==========================================

  Future<bool> createCategory({
    required int restaurantId,
    required String name,
    String? description,
  }) async {
    _isSubmitting = true;
    _clearMessages();

    notifyListeners();

    try {
      await _service.createCategory(
        restaurantId: restaurantId,
        name: name,
        description: description,
      );

      _successMessage = 'Thêm danh mục món ăn thành công.';

      await fetchCategories(preserveMessages: true);

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');

      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // ==========================================
  // 19. CẬP NHẬT DANH MỤC
  // ==========================================

  Future<bool> updateCategory({
    required String id,
    required String name,
    String? description,
  }) async {
    _isSubmitting = true;
    _clearMessages();

    notifyListeners();

    try {
      final updatedCategory = await _service.updateCategory(
        id: id,
        name: name,
        description: description,
      );

      _selectedCategory = updatedCategory;

      _successMessage = 'Cập nhật danh mục thành công.';

      await fetchCategories(preserveMessages: true);

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');

      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // ==========================================
  // 20. XÓA DANH MỤC
  // ==========================================

  Future<bool> deleteCategory(String id) async {
    _isDeleting = true;
    _clearMessages();

    notifyListeners();

    try {
      await _service.deleteCategory(id);

      _successMessage = 'Xóa danh mục món ăn thành công.';

      // Nếu xóa bản ghi cuối cùng trên trang hiện tại,
      // quay về trang trước đó.
      if (_categories.length == 1 && _currentPage > 1) {
        _currentPage--;
      }

      await fetchCategories(preserveMessages: true);

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');

      return false;
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  // ==========================================
  // 21. CẬP NHẬT TRẠNG THÁI DANH MỤC
  // ==========================================

  Future<bool> updateCategoryStatus({
    required String id,
    required bool status,
  }) async {
    _isUpdatingStatus = true;
    _clearMessages();

    notifyListeners();

    try {
      final updatedCategory = await _service.updateCategoryStatus(
        id: id,
        status: status,
      );

      _selectedCategory = updatedCategory;

      _successMessage = status
          ? 'Đã kích hoạt danh mục món ăn.'
          : 'Đã ngừng hoạt động danh mục món ăn.';

      await fetchCategories(preserveMessages: true);

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');

      return false;
    } finally {
      _isUpdatingStatus = false;
      notifyListeners();
    }
  }
}
