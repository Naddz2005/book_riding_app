import 'package:flutter/foundation.dart';

import '../models/driver_model.dart';
import '../models/driver_pagination_model.dart';
import '../services/driver_service.dart';

class DriverProvider extends ChangeNotifier {
  final DriverService _service = DriverService();

  DriverModel? _selectedDriver;
  bool _isDetailLoading = false;
  String? _detailErrorMessage;

  DriverModel? get selectedDriver => _selectedDriver;
  bool get isDetailLoading => _isDetailLoading;
  String? get detailErrorMessage => _detailErrorMessage;

  List<DriverModel> _drivers = [];
  DriverPaginationModel? _pagination;

  bool _isLoading = false;
  String? _errorMessage;

  int _currentPage = 1;
  final int _limit = 10;

  bool _isActionLoading = false;

  List<DriverModel> get drivers => _drivers;
  DriverPaginationModel? get pagination => _pagination;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get currentPage => _currentPage;
  bool get isActionLoading => _isActionLoading;

  Future<void> fetchDrivers({int? page}) async {
    if (page != null) {
      _currentPage = page;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getDrivers(
        page: _currentPage,
        limit: _limit,
      );

      _drivers = result['drivers'] as List<DriverModel>;
      _pagination = result['pagination'] as DriverPaginationModel;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await fetchDrivers(page: _currentPage);
  }

  Future<void> goToPage(int page) async {
    if (_pagination == null) return;
    if (page < 1 || page > _pagination!.totalPages) return;

    await fetchDrivers(page: page);
  }

  Future<void> fetchDriverDetail(String driverId) async {
    _isDetailLoading = true;
    _detailErrorMessage = null;
    _selectedDriver = null;
    notifyListeners();

    try {
      _selectedDriver = await _service.getDriverDetail(driverId);
    } catch (e) {
      _detailErrorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }

  Future<String> approveDriver(String driverId) {
    return _performAction(driverId, _service.approveDriver);
  }

  Future<String> rejectDriver(String driverId) {
    return _performAction(driverId, _service.rejectDriver);
  }

  Future<String> suspendDriver(String driverId) {
    return _performAction(driverId, _service.suspendDriver);
  }

  Future<String> unsuspendDriver(String driverId) {
    return _performAction(driverId, _service.unsuspendDriver);
  }

  Future<String> _performAction(
    String driverId,
    Future<String> Function(String) action,
  ) async {
    if (_isActionLoading) {
      throw Exception('Đang xử lý thao tác, vui lòng chờ.');
    }

    _isActionLoading = true;
    notifyListeners();

    try {
      final message = await action(driverId);

      // Tải lại dữ liệu chi tiết và danh sách sau khi cập nhật.
      await fetchDriverDetail(driverId);
      await fetchDrivers(page: _currentPage);

      return message;
    } catch (e) {
      rethrow;
    } finally {
      _isActionLoading = false;
      notifyListeners();
    }
  }
}
