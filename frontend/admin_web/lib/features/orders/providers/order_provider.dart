import 'package:flutter/foundation.dart';

import '../models/order_model.dart';
import '../models/order_pagination_model.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService _orderService = OrderService();

  // ==========================================
  // DANH SÁCH ĐƠN HÀNG
  // ==========================================

  List<OrderModel> _orders = [];
  OrderPaginationModel? _pagination;

  bool _isLoading = false;
  String? _errorMessage;

  int _currentPage = 1;
  final int _limit = 5;

  // ==========================================
  // TÌM KIẾM VÀ LỌC
  // ==========================================

  String _searchQuery = '';
  String _statusFilter = 'ALL';
  String _serviceFilter = 'ALL';

  // ==========================================
  // CHI TIẾT ĐƠN HÀNG
  // ==========================================

  OrderModel? _selectedOrder;
  bool _isDetailLoading = false;
  String? _detailErrorMessage;

  // ==========================================
  // GETTERS
  // ==========================================

  List<OrderModel> get orders => _orders;

  OrderPaginationModel? get pagination => _pagination;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  int get currentPage => _currentPage;

  int get limit => _limit;

  int get totalPages => _pagination?.totalPages ?? 0;

  int get totalOrders => _pagination?.total ?? 0;

  String get searchQuery => _searchQuery;

  String get statusFilter => _statusFilter;

  String get serviceFilter => _serviceFilter;

  OrderModel? get selectedOrder => _selectedOrder;

  bool get isDetailLoading => _isDetailLoading;

  String? get detailErrorMessage => _detailErrorMessage;

  // ==========================================
  // DANH SÁCH SAU KHI TÌM KIẾM VÀ LỌC
  // ==========================================

  List<OrderModel> get filteredOrders {
    return _orders.where((order) {
      final keyword = _normalize(_searchQuery);

      final matchesSearch =
          keyword.isEmpty ||
          _normalize(order.maDon).contains(keyword) ||
          _normalize(order.tenKhachHang ?? '').contains(keyword) ||
          _normalize(order.tenTaiXe ?? '').contains(keyword) ||
          _normalize(order.sdtKhachHang ?? '').contains(keyword) ||
          _normalize(order.sdtTaiXe ?? '').contains(keyword);

      final matchesStatus =
          _statusFilter == 'ALL' || order.trangThai == _statusFilter;

      final matchesService =
          _serviceFilter == 'ALL' || order.maDichVu == _serviceFilter;

      return matchesSearch && matchesStatus && matchesService;
    }).toList();
  }

  // ==========================================
  // CHUẨN HÓA CHUỖI TIẾNG VIỆT
  // ==========================================

  String _normalize(String value) {
    const vietnameseCharacters =
        'àáạảãâầấậẩẫăằắặẳẵ'
        'èéẹẻẽêềếệểễ'
        'ìíịỉĩ'
        'òóọỏõôồốộổỗơờớợởỡ'
        'ùúụủũưừứựửữ'
        'ỳýỵỷỹ'
        'đ';

    const replacementCharacters =
        'aaaaaaaaaaaaaaaaa'
        'eeeeeeeeeee'
        'iiiii'
        'ooooooooooooooooo'
        'uuuuuuuuuuu'
        'yyyyy'
        'd';

    String result = value.toLowerCase();

    for (int i = 0; i < vietnameseCharacters.length; i++) {
      result = result.replaceAll(
        vietnameseCharacters[i],
        replacementCharacters[i],
      );
    }

    return result;
  }

  // ==========================================
  // TẢI DANH SÁCH ĐƠN HÀNG
  // ==========================================

  Future<void> fetchOrders({int? page}) async {
    if (_isLoading) return;

    if (page != null) {
      _currentPage = page;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _orderService.getOrders(
        page: _currentPage,
        limit: _limit,
      );

      _orders = result['orders'] as List<OrderModel>;
      _pagination = result['pagination'] as OrderPaginationModel;

      // Đồng bộ lại trang theo dữ liệu Backend trả về.
      _currentPage = _pagination!.page;
    } catch (e) {
      _errorMessage = _getErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==========================================
  // LÀM MỚI DANH SÁCH
  // ==========================================

  Future<void> refresh() async {
    await fetchOrders(page: _currentPage);
  }

  // ==========================================
  // CHUYỂN TRANG
  // ==========================================

  Future<void> goToPage(int page) async {
    if (page < 1 || page > totalPages) return;
    if (page == _currentPage || _isLoading) return;

    await fetchOrders(page: page);
  }

  Future<void> nextPage() async {
    if (_currentPage < totalPages) {
      await goToPage(_currentPage + 1);
    }
  }

  Future<void> previousPage() async {
    if (_currentPage > 1) {
      await goToPage(_currentPage - 1);
    }
  }

  // ==========================================
  // TÌM KIẾM
  // ==========================================

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  // ==========================================
  // LỌC THEO TRẠNG THÁI
  // ==========================================

  void setStatusFilter(String value) {
    _statusFilter = value;
    notifyListeners();
  }

  // ==========================================
  // LỌC THEO DỊCH VỤ
  // ==========================================

  void setServiceFilter(String value) {
    _serviceFilter = value;
    notifyListeners();
  }

  // ==========================================
  // XÓA TẤT CẢ BỘ LỌC
  // ==========================================

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = 'ALL';
    _serviceFilter = 'ALL';
    notifyListeners();
  }

  // ==========================================
  // LẤY CHI TIẾT ĐƠN HÀNG
  // ==========================================

  Future<void> fetchOrderDetail(String id) async {
    _isDetailLoading = true;
    _detailErrorMessage = null;
    _selectedOrder = null;
    notifyListeners();

    try {
      _selectedOrder = await _orderService.getOrderDetail(id);
    } catch (e) {
      _detailErrorMessage = _getErrorMessage(e);
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }

  // ==========================================
  // XÓA THÔNG TIN CHI TIẾT ĐANG CHỌN
  // ==========================================

  void clearSelectedOrder() {
    _selectedOrder = null;
    _detailErrorMessage = null;
    _isDetailLoading = false;
    notifyListeners();
  }

  // ==========================================
  // XỬ LÝ THÔNG BÁO LỖI
  // ==========================================

  String _getErrorMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}
