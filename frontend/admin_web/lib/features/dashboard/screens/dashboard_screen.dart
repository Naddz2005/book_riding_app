import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/providers/auth_provider.dart';
import '../models/dashboard_overview_model.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/dashboard_charts.dart';
import '../widgets/recent_orders_table.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<DashboardProvider>().refreshAll();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AuthProvider>().admin;
    final dashboard = context.watch<DashboardProvider>();

    return RefreshIndicator(
      onRefresh: dashboard.refreshAll,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Xin chào, Admin!',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Chào mừng bạn quay trở lại hệ thống quản trị Ride Booking.',
              style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 28),

            _buildAdminInfo(
              admin?.tenDangNhap ?? '',
              admin?.email ?? 'Chưa cập nhật',
              admin?.soDienThoai ?? '',
              admin?.vaiTro ?? '',
            ),

            const SizedBox(height: 28),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Tổng quan hệ thống',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Tải lại dữ liệu',
                  onPressed: dashboard.isLoading || dashboard.isLoadingOrders
                      ? null
                      : dashboard.refreshAll,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            const SizedBox(height: 14),

            if (dashboard.isLoading && dashboard.overview == null)
              const _LoadingView()
            else if (dashboard.errorMessage != null &&
                dashboard.overview == null)
              _ErrorView(
                message: dashboard.errorMessage!,
                onRetry: dashboard.fetchOverview,
              )
            else if (dashboard.overview != null)
              _buildStatistics(dashboard.overview!)
            else
              const _LoadingView(),
            const SizedBox(height: 28),

            if (dashboard.overview != null) ...[
              const Text(
                'Biểu đồ thống kê',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 14),
              DashboardCharts(data: dashboard.overview!),
              const SizedBox(height: 28),
            ],

            RecentOrdersTable(
              orders: dashboard.recentOrders,
              isLoading: dashboard.isLoadingOrders,
              errorMessage: dashboard.ordersErrorMessage,
              onRetry: dashboard.fetchRecentOrders,
            ),
            if (dashboard.isLoading && dashboard.overview != null)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: LinearProgressIndicator(),
              ),

            if (dashboard.errorMessage != null && dashboard.overview != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  'Không thể cập nhật dữ liệu: ${dashboard.errorMessage}',
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminInfo(
    String username,
    String email,
    String phone,
    String role,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EDF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin phiên quản trị',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 18),
          _infoRow('Tên đăng nhập', username),
          _infoRow('Email', email),
          _infoRow('Số điện thoại', phone),
          _infoRow('Vai trò', role),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(DashboardOverviewModel data) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1100
            ? 4
            : constraints.maxWidth >= 650
            ? 2
            : 1;

        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: columns == 1 ? 3.2 : 1.8,
          children: [
            _OverviewCard(
              title: 'Tổng tài khoản',
              value: _formatNumber(data.totalAccounts),
              icon: Icons.people_outline,
              description: 'Toàn bộ tài khoản',
            ),
            _OverviewCard(
              title: 'Khách hàng',
              value: _formatNumber(data.totalCustomers),
              icon: Icons.person_outline,
              description: 'Tài khoản khách hàng',
            ),
            _OverviewCard(
              title: 'Tài xế',
              value: _formatNumber(data.totalDrivers),
              icon: Icons.directions_car_outlined,
              description:
                  '${_formatNumber(data.onlineDrivers)} đang trực tuyến',
            ),
            _OverviewCard(
              title: 'Tổng đơn hàng',
              value: _formatNumber(data.totalOrders),
              icon: Icons.receipt_long_outlined,
              description: 'Toàn bộ đơn hàng',
            ),
            _OverviewCard(
              title: 'Đơn hoàn thành',
              value: _formatNumber(data.completedOrders),
              icon: Icons.task_alt,
              description: 'Đơn hàng hoàn thành',
            ),
            _OverviewCard(
              title: 'Đơn đã hủy',
              value: _formatNumber(data.cancelledOrders),
              icon: Icons.cancel_outlined,
              description: 'Đơn hàng đã hủy',
            ),
            _OverviewCard(
              title: 'Tài xế trực tuyến',
              value: _formatNumber(data.onlineDrivers),
              icon: Icons.online_prediction,
              description: 'Đang sẵn sàng nhận đơn',
            ),
            _OverviewCard(
              title: 'Tổng doanh thu',
              value: '${_formatNumber(data.totalRevenue.round())} đ',
              icon: Icons.payments_outlined,
              description: 'Doanh thu hệ thống',
            ),
          ],
        );
      },
    );
  }

  String _formatNumber(int number) {
    final value = number.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < value.length; i++) {
      if (i > 0 && (value.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(value[i]);
    }

    return buffer.toString();
  }
}

class _OverviewCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final String description;

  const _OverviewCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EDF3)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF1565C0), size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 220,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Đang tải dữ liệu Dashboard...',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFCDD2)),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_outlined, color: Colors.red, size: 42),
          const SizedBox(height: 12),
          const Text(
            'Không thể tải dữ liệu Dashboard',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }
}
