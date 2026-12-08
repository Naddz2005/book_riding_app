import 'package:flutter/foundation.dart';

import '../models/account_model.dart';
import '../models/account_pagination_model.dart';
import '../services/account_service.dart';

class AccountProvider extends ChangeNotifier {
  final AccountService _service = AccountService();

  List<AccountModel> _accounts = [];

  AccountPaginationModel? _pagination;

  bool _isLoading = false;
  bool _isUpdating = false;

  String? _errorMessage;

  String _keyword = '';
  String? _selectedRole;
  String? _selectedStatus;

  List<AccountModel> get accounts => _accounts;
  AccountPaginationModel? get pagination => _pagination;

  bool get isLoading => _isLoading;
  bool get isUpdating => _isUpdating;

  String? get errorMessage => _errorMessage;

  String get keyword => _keyword;
  String? get selectedRole => _selectedRole;
  String? get selectedStatus => _selectedStatus;

  Future<void> fetchAccounts({int page = 1}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getAccounts(
        page: page,
        limit: 10,
        keyword: _keyword,
        role: _selectedRole,
        status: _selectedStatus,
      );

      _accounts = result['accounts'] as List<AccountModel>;
      _pagination = result['pagination'] as AccountPaginationModel;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> search(String keyword) async {
    _keyword = keyword;
    await fetchAccounts(page: 1);
  }

  Future<void> filterByRole(String? role) async {
    _selectedRole = role;
    await fetchAccounts(page: 1);
  }

  Future<void> filterByStatus(String? status) async {
    _selectedStatus = status;
    await fetchAccounts(page: 1);
  }

  Future<bool> changeStatus({
    required AccountModel account,
    required String newStatus,
  }) async {
    _isUpdating = true;
    notifyListeners();

    try {
      await _service.updateAccountStatus(
        accountId: account.id,
        status: newStatus,
      );

      await fetchAccounts(page: _pagination?.page ?? 1);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }
}
