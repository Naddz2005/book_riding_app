import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../models/menu_item_model.dart';
import '../models/menu_item_pagination_model.dart';
import '../services/menu_item_service.dart';

class MenuItemProvider extends ChangeNotifier {
  final MenuItemService _menuItemService = MenuItemService();

  // ==========================================
  // DỮ LIỆU
  // ==========================================

  List<MenuItemModel> _menuItems = [];

  MenuItemModel? _selectedMenuItem;

  MenuItemPaginationModel _pagination = MenuItemPaginationModel(
    total: 0,
    page: 1,
    limit: 10,
    totalPages: 0,
  );

  // ==========================================
  // TRẠNG THÁI
  // ==========================================

  bool _isLoading = false;
  bool _isDetailLoading = false;
  bool _isSubmitting = false;
  bool _isDeleting = false;
  bool _isUpdatingStatus = false;

  String? _errorMessage;
  String? _successMessage;

  // ==========================================
  // BỘ LỌC VÀ PHÂN TRANG
  // ==========================================

  String _keyword = '';
  int? _restaurantId;
  int? _categoryId;
  bool? _status;

  int _currentPage = 1;
  int _limit = 10;

  // ==========================================
  // GETTERS
  // ==========================================

  List<MenuItemModel> get menuItems => _menuItems;

  MenuItemModel? get selectedMenuItem => _selectedMenuItem;

  MenuItemPaginationModel get pagination => _pagination;

  bool get isLoading => _isLoading;

  bool get isDetailLoading => _isDetailLoading;

  bool get isSubmitting => _isSubmitting;

  bool get isDeleting => _isDeleting;

  bool get isUpdatingStatus => _isUpdatingStatus;

  String? get errorMessage => _errorMessage;

  String? get successMessage => _successMessage;

  String get keyword => _keyword;

  int? get restaurantId => _restaurantId;

  int? get categoryId => _categoryId;

  bool? get status => _status;

  int get currentPage => _currentPage;

  int get limit => _limit;

  int get totalItems => _pagination.total;

  int get totalPages => _pagination.totalPages;

  bool get hasNextPage => _pagination.hasNextPage;

  bool get hasPreviousPage => _pagination.hasPreviousPage;

  // ==========================================
  // 1. LẤY DANH SÁCH MÓN ĂN
  // ==========================================

  Future<void> fetchMenuItems({bool preserveMessages = false}) async {
    _isLoading = true;

    if (!preserveMessages) {
      _errorMessage = null;
      _successMessage = null;
    }

    notifyListeners();

    try {
      final result = await _menuItemService.getMenuItems(
        restaurantId: _restaurantId,
        categoryId: _categoryId,
        keyword: _keyword,
        status: _status,
        page: _currentPage,
        limit: _limit,
      );

      _menuItems = result['items'] as List<MenuItemModel>;

      _pagination = result['pagination'] as MenuItemPaginationModel;

      _errorMessage = null;
    } on DioException catch (e) {
      _errorMessage = _getErrorMessage(e);
    } catch (e) {
      _errorMessage = 'Không thể tải danh sách món ăn: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==========================================
  // 2. LÀM MỚI DANH SÁCH
  // ==========================================

  Future<void> refreshMenuItems() async {
    await fetchMenuItems();
  }

  // ==========================================
  // 3. TÌM KIẾM MÓN ĂN
  // ==========================================

  Future<void> searchMenuItems(String value) async {
    _keyword = value.trim();
    _currentPage = 1;

    await fetchMenuItems();
  }

  // ==========================================
  // 4. LỌC THEO NHÀ HÀNG
  // ==========================================

  Future<void> filterByRestaurant(int? id) async {
    _restaurantId = id;
    _currentPage = 1;

    await fetchMenuItems();
  }

  // ==========================================
  // 5. LỌC THEO DANH MỤC
  // ==========================================

  Future<void> filterByCategory(int? id) async {
    _categoryId = id;
    _currentPage = 1;

    await fetchMenuItems();
  }

  // ==========================================
  // 6. LỌC THEO TRẠNG THÁI KINH DOANH
  // ==========================================

  Future<void> filterByStatus(bool? value) async {
    _status = value;
    _currentPage = 1;

    await fetchMenuItems();
  }

  // ==========================================
  // 7. XÓA TẤT CẢ BỘ LỌC
  // ==========================================

  Future<void> clearFilters() async {
    _keyword = '';
    _restaurantId = null;
    _categoryId = null;
    _status = null;

    _currentPage = 1;

    await fetchMenuItems();
  }

  // ==========================================
  // 8. CHUYỂN TRANG
  // ==========================================

  Future<void> goToPage(int page) async {
    if (page < 1 || page > _pagination.totalPages) {
      return;
    }

    if (page == _currentPage) {
      return;
    }

    _currentPage = page;

    await fetchMenuItems();
  }

  // ==========================================
  // 9. THAY ĐỔI SỐ LƯỢNG MÓN ĂN MỖI TRANG
  // ==========================================

  Future<void> changeLimit(int value) async {
    if (value <= 0) return;

    _limit = value;
    _currentPage = 1;

    await fetchMenuItems();
  }

  // ==========================================
  // 10. LẤY CHI TIẾT MÓN ĂN
  // ==========================================

  Future<void> fetchMenuItemDetail(String id) async {
    _isDetailLoading = true;
    _selectedMenuItem = null;
    _errorMessage = null;

    notifyListeners();

    try {
      _selectedMenuItem = await _menuItemService.getMenuItemDetail(id);
    } on DioException catch (e) {
      _errorMessage = _getErrorMessage(e);
    } catch (e) {
      _errorMessage = 'Không thể tải chi tiết món ăn: $e';
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }

  // ==========================================
  // 11. XÓA MÓN ĂN ĐANG CHỌN
  // ==========================================

  void clearSelectedMenuItem() {
    _selectedMenuItem = null;
    _errorMessage = null;
    _successMessage = null;

    notifyListeners();
  }

  // ==========================================
  // 12. THÊM MÓN ĂN
  // ==========================================

  Future<bool> createMenuItem({
    required int categoryId,
    required String name,
    String? description,
    required double price,
    String? image,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    _successMessage = null;

    notifyListeners();

    try {
      await _menuItemService.createMenuItem(
        categoryId: categoryId,
        name: name,
        description: description,
        price: price,
        image: image,
      );

      _successMessage = 'Thêm món ăn thành công!';

      _currentPage = 1;

      await fetchMenuItems(preserveMessages: true);

      return true;
    } on DioException catch (e) {
      _errorMessage = _getErrorMessage(e);
      return false;
    } catch (e) {
      _errorMessage = 'Không thể thêm món ăn: $e';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // ==========================================
  // 13. CẬP NHẬT MÓN ĂN
  // ==========================================

  Future<bool> updateMenuItem({
    required String id,
    required int categoryId,
    required String name,
    String? description,
    required double price,
    String? image,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    _successMessage = null;

    notifyListeners();

    try {
      _selectedMenuItem = await _menuItemService.updateMenuItem(
        id: id,
        categoryId: categoryId,
        name: name,
        description: description,
        price: price,
        image: image,
      );

      _successMessage = 'Cập nhật món ăn thành công!';

      await fetchMenuItems(preserveMessages: true);

      return true;
    } on DioException catch (e) {
      _errorMessage = _getErrorMessage(e);
      return false;
    } catch (e) {
      _errorMessage = 'Không thể cập nhật món ăn: $e';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // ==========================================
  // 14. XÓA MÓN ĂN
  // ==========================================

  Future<bool> deleteMenuItem(String id) async {
    _isDeleting = true;
    _errorMessage = null;
    _successMessage = null;

    notifyListeners();

    try {
      await _menuItemService.deleteMenuItem(id);

      _successMessage = 'Xóa món ăn thành công!';

      if (_selectedMenuItem?.monAnId.toString() == id) {
        _selectedMenuItem = null;
      }

      // Nếu xóa phần tử cuối cùng của trang,
      // chuyển về trang trước nếu cần.
      if (_menuItems.length == 1 && _currentPage > 1) {
        _currentPage--;
      }

      await fetchMenuItems(preserveMessages: true);

      return true;
    } on DioException catch (e) {
      _errorMessage = _getErrorMessage(e);
      return false;
    } catch (e) {
      _errorMessage = 'Không thể xóa món ăn: $e';
      return false;
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  // ==========================================
  // 15. CẬP NHẬT TRẠNG THÁI KINH DOANH
  // ==========================================

  Future<bool> updateMenuItemStatus({
    required String id,
    required bool status,
  }) async {
    _isUpdatingStatus = true;
    _errorMessage = null;
    _successMessage = null;

    notifyListeners();

    try {
      _selectedMenuItem = await _menuItemService.updateMenuItemStatus(
        id: id,
        status: status,
      );

      _successMessage = status
          ? 'Đã bật kinh doanh món ăn!'
          : 'Đã ngừng kinh doanh món ăn!';

      await fetchMenuItems(preserveMessages: true);

      return true;
    } on DioException catch (e) {
      _errorMessage = _getErrorMessage(e);
      return false;
    } catch (e) {
      _errorMessage = 'Không thể cập nhật trạng thái: $e';
      return false;
    } finally {
      _isUpdatingStatus = false;
      notifyListeners();
    }
  }

  // ==========================================
  // 16. XÓA THÔNG BÁO
  // ==========================================

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;

    notifyListeners();
  }

  // ==========================================
  // 17. XỬ LÝ THÔNG BÁO LỖI TỪ DIO
  // ==========================================

  String _getErrorMessage(DioException e) {
    final responseData = e.response?.data;

    if (responseData is Map) {
      final message = responseData['message'];

      if (message != null && message.toString().isNotEmpty) {
        return message.toString();
      }
    }

    return e.message ?? 'Đã xảy ra lỗi khi kết nối máy chủ.';
  }
}
