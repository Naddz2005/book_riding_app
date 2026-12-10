import 'package:flutter/foundation.dart';

import '../models/service_model.dart';
import '../models/service_pagination_model.dart';
import '../services/service_service.dart';

class ServiceProvider extends ChangeNotifier {
  final ServiceService _serviceService = ServiceService();

  // Danh sách dịch vụ
  List<ServiceModel> _services = [];

  // Phân trang
  ServicePaginationModel? _pagination;
  int _currentPage = 1;
  final int _limit = 10;

  // Trạng thái danh sách
  bool _isLoading = false;
  String? _errorMessage;

  // Tìm kiếm và lọc
  String _searchQuery = '';
  String _statusFilter = 'ALL';

  // Chi tiết dịch vụ
  ServiceModel? _selectedService;
  bool _isDetailLoading = false;
  String? _detailErrorMessage;

  // Trạng thái thao tác
  bool _isSubmitting = false;

  // ================= GETTERS =================

  List<ServiceModel> get services => _services;

  ServicePaginationModel? get pagination => _pagination;

  int get currentPage => _currentPage;

  int get totalPages => _pagination?.totalPages ?? 0;

  int get totalServices => _pagination?.total ?? 0;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  String get searchQuery => _searchQuery;

  String get statusFilter => _statusFilter;

  ServiceModel? get selectedService => _selectedService;

  bool get isDetailLoading => _isDetailLoading;

  String? get detailErrorMessage => _detailErrorMessage;

  bool get isSubmitting => _isSubmitting;

  // ================= FILTERED SERVICES =================

  List<ServiceModel> get filteredServices {
    return _services.where((service) {
      final keyword = _normalize(_searchQuery);

      final matchesSearch =
          keyword.isEmpty ||
          _normalize(service.maDichVu).contains(keyword) ||
          _normalize(service.tenDichVu).contains(keyword);

      final matchesStatus =
          _statusFilter == 'ALL' ||
          (_statusFilter == 'ACTIVE' && service.trangThai) ||
          (_statusFilter == 'INACTIVE' && !service.trangThai);

      return matchesSearch && matchesStatus;
    }).toList();
  }

  // ================= FETCH SERVICES =================

  Future<void> fetchServices({int? page}) async {
    if (_isLoading) return;

    if (page != null) {
      _currentPage = page;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _serviceService.getServices(
        page: _currentPage,
        limit: _limit,
      );

      _services = result['services'] as List<ServiceModel>;
      _pagination = result['pagination'] as ServicePaginationModel;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshServices() async {
    await fetchServices(page: _currentPage);
  }

  // ================= PAGINATION =================

  Future<void> goToPage(int page) async {
    if (page < 1 || page > totalPages || page == _currentPage) {
      return;
    }

    await fetchServices(page: page);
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

  // ================= SEARCH =================

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  // ================= STATUS FILTER =================

  void setStatusFilter(String value) {
    _statusFilter = value;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = 'ALL';
    notifyListeners();
  }

  // ================= SERVICE DETAIL =================

  Future<void> fetchServiceDetail(String id) async {
    _isDetailLoading = true;
    _detailErrorMessage = null;
    _selectedService = null;
    notifyListeners();

    try {
      _selectedService = await _serviceService.getServiceDetail(id);
    } catch (e) {
      _detailErrorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }

  void clearSelectedService() {
    _selectedService = null;
    _detailErrorMessage = null;
    notifyListeners();
  }

  // ================= CREATE SERVICE =================

  Future<bool> createService({
    required String maDichVu,
    required String tenDichVu,
    String? moTa,
    required double giaCoBan,
    required double giaMoiKm,
    required bool trangThai,
  }) async {
    if (_isSubmitting) return false;

    _isSubmitting = true;
    notifyListeners();

    try {
      await _serviceService.createService(
        maDichVu: maDichVu,
        tenDichVu: tenDichVu,
        moTa: moTa,
        giaCoBan: giaCoBan,
        giaMoiKm: giaMoiKm,
        trangThai: trangThai,
      );

      await fetchServices(page: 1);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // ================= UPDATE SERVICE =================

  Future<bool> updateService({
    required String id,
    required String tenDichVu,
    String? moTa,
    required double giaCoBan,
    required double giaMoiKm,
    required bool trangThai,
  }) async {
    if (_isSubmitting) return false;

    _isSubmitting = true;
    notifyListeners();

    try {
      await _serviceService.updateService(
        id: id,
        tenDichVu: tenDichVu,
        moTa: moTa,
        giaCoBan: giaCoBan,
        giaMoiKm: giaMoiKm,
        trangThai: trangThai,
      );

      await fetchServices(page: _currentPage);
      await fetchServiceDetail(id);

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // ================= UPDATE SERVICE STATUS =================

  Future<bool> updateServiceStatus({
    required String id,
    required bool trangThai,
  }) async {
    try {
      await _serviceService.updateServiceStatus(id: id, trangThai: trangThai);

      await fetchServices(page: _currentPage);

      if (_selectedService?.loaiDichVuId == id) {
        await fetchServiceDetail(id);
      }

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // ================= NORMALIZE SEARCH =================

  String _normalize(String value) {
    const vietnameseMap = {
      'à': 'a',
      'á': 'a',
      'ạ': 'a',
      'ả': 'a',
      'ã': 'a',
      'â': 'a',
      'ầ': 'a',
      'ấ': 'a',
      'ậ': 'a',
      'ẩ': 'a',
      'ẫ': 'a',
      'ă': 'a',
      'ằ': 'a',
      'ắ': 'a',
      'ặ': 'a',
      'ẳ': 'a',
      'ẵ': 'a',
      'è': 'e',
      'é': 'e',
      'ẹ': 'e',
      'ẻ': 'e',
      'ẽ': 'e',
      'ê': 'e',
      'ề': 'e',
      'ế': 'e',
      'ệ': 'e',
      'ể': 'e',
      'ễ': 'e',
      'ì': 'i',
      'í': 'i',
      'ị': 'i',
      'ỉ': 'i',
      'ĩ': 'i',
      'ò': 'o',
      'ó': 'o',
      'ọ': 'o',
      'ỏ': 'o',
      'õ': 'o',
      'ô': 'o',
      'ồ': 'o',
      'ố': 'o',
      'ộ': 'o',
      'ổ': 'o',
      'ỗ': 'o',
      'ơ': 'o',
      'ờ': 'o',
      'ớ': 'o',
      'ợ': 'o',
      'ở': 'o',
      'ỡ': 'o',
      'ù': 'u',
      'ú': 'u',
      'ụ': 'u',
      'ủ': 'u',
      'ũ': 'u',
      'ư': 'u',
      'ừ': 'u',
      'ứ': 'u',
      'ự': 'u',
      'ử': 'u',
      'ữ': 'u',
      'ỳ': 'y',
      'ý': 'y',
      'ỵ': 'y',
      'ỷ': 'y',
      'ỹ': 'y',
      'đ': 'd',
    };

    var result = value.toLowerCase();

    vietnameseMap.forEach((key, replacement) {
      result = result.replaceAll(key, replacement);
    });

    return result.trim();
  }
}
