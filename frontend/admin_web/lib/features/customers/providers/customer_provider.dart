import 'package:flutter/foundation.dart';

import '../models/customer_model.dart';
import '../models/customer_pagination_model.dart';
import '../services/customer_service.dart';

class CustomerProvider extends ChangeNotifier {
  final CustomerService _service = CustomerService();

  List<CustomerModel> _customers = [];
  CustomerPaginationModel? _pagination;

  bool _isLoading = false;
  String? _errorMessage;

  int _currentPage = 1;
  final int _limit = 10;

  List<CustomerModel> get customers => _customers;
  CustomerPaginationModel? get pagination => _pagination;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get currentPage => _currentPage;

  CustomerModel? _selectedCustomer;
  bool _isDetailLoading = false;
  String? _detailErrorMessage;

  CustomerModel? get selectedCustomer => _selectedCustomer;
  bool get isDetailLoading => _isDetailLoading;
  String? get detailErrorMessage => _detailErrorMessage;

  bool _isActionLoading = false;

  bool get isActionLoading => _isActionLoading;

  Future<void> fetchCustomers({int? page}) async {
    if (page != null) {
      _currentPage = page;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getCustomers(
        page: _currentPage,
        limit: _limit,
      );

      _customers = result['customers'] as List<CustomerModel>;
      _pagination = result['pagination'] as CustomerPaginationModel;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await fetchCustomers(page: _currentPage);
  }

  Future<void> goToPage(int page) async {
    if (_pagination == null) return;

    if (page < 1 || page > _pagination!.totalPages) return;

    await fetchCustomers(page: page);
  }

  Future<void> fetchCustomerDetail(String customerId) async {
    _isDetailLoading = true;
    _detailErrorMessage = null;
    _selectedCustomer = null;
    notifyListeners();

    try {
      _selectedCustomer = await _service.getCustomerDetail(customerId);
    } catch (e) {
      _detailErrorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }

  Future<String> lockCustomer(String customerId) {
    return _performAction(customerId, _service.lockCustomer);
  }

  Future<String> unlockCustomer(String customerId) {
    return _performAction(customerId, _service.unlockCustomer);
  }

  Future<String> _performAction(
    String customerId,
    Future<String> Function(String) action,
  ) async {
    if (_isActionLoading) {
      throw Exception('Đang xử lý thao tác, vui lòng chờ.');
    }

    _isActionLoading = true;
    notifyListeners();

    try {
      final message = await action(customerId);

      await fetchCustomerDetail(customerId);
      await fetchCustomers(page: _currentPage);

      return message;
    } finally {
      _isActionLoading = false;
      notifyListeners();
    }
  }
}
