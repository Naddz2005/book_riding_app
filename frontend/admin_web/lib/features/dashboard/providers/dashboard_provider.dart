import 'package:flutter/foundation.dart';

import '../models/dashboard_overview_model.dart';
import '../models/dashboard_order_model.dart';
import '../services/dashboard_service.dart';
import '../services/recent_orders_service.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardService _dashboardService = DashboardService();
  final RecentOrdersService _ordersService = RecentOrdersService();

  DashboardOverviewModel? _overview;
  List<DashboardOrderModel> _recentOrders = [];

  bool _isLoading = false;
  bool _isLoadingOrders = false;

  String? _errorMessage;
  String? _ordersErrorMessage;

  DashboardOverviewModel? get overview => _overview;
  List<DashboardOrderModel> get recentOrders => _recentOrders;

  bool get isLoading => _isLoading;
  bool get isLoadingOrders => _isLoadingOrders;

  String? get errorMessage => _errorMessage;
  String? get ordersErrorMessage => _ordersErrorMessage;

  Future<void> fetchOverview() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _overview = await _dashboardService.getOverview();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRecentOrders() async {
    _isLoadingOrders = true;
    _ordersErrorMessage = null;
    notifyListeners();

    try {
      _recentOrders = await _ordersService.getRecentOrders();
    } catch (e) {
      _ordersErrorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingOrders = false;
      notifyListeners();
    }
  }

  Future<void> refreshAll() async {
    await Future.wait([fetchOverview(), fetchRecentOrders()]);
  }
}
