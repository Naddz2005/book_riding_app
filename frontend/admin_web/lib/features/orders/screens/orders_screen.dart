import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/order_model.dart';
import '../providers/order_provider.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<OrderProvider>().fetchOrders(page: 1);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, provider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, provider),
              const SizedBox(height: 24),
              _buildStatistics(provider),
              const SizedBox(height: 24),
              _buildFilterSection(provider),
              const SizedBox(height: 20),
              _buildOrderTable(provider),
              const SizedBox(height: 20),
              if (!provider.isLoading &&
                  provider.errorMessage == null &&
                  provider.pagination != null)
                _buildPagination(provider),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildHeader(BuildContext context, OrderProvider provider) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Quản lý đơn hàng',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Theo dõi và tra cứu lịch sử đơn hàng trong hệ thống.',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: provider.isLoading ? null : () => provider.refresh(),
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('Làm mới'),
        ),
      ],
    );
  }

  // ==========================================
  // THỐNG KÊ
  // ==========================================

  Widget _buildStatistics(OrderProvider provider) {
    final orders = provider.orders;

    final completedCount = orders
        .where((order) => order.trangThai == 'COMPLETED')
        .length;

    final cancelledCount = orders
        .where((order) => order.trangThai == 'CANCELLED')
        .length;

    final foodCount = orders.where((order) => order.maDichVu == 'FOOD').length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 850;
        final cardWidth = isWide
            ? (constraints.maxWidth - 48) / 4
            : (constraints.maxWidth - 16) / 2;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _buildStatCard(
              width: cardWidth,
              title: 'Tổng đơn hàng',
              value: provider.totalOrders.toString(),
              icon: Icons.receipt_long_outlined,
              color: Colors.blue,
            ),
            _buildStatCard(
              width: cardWidth,
              title: 'Hoàn thành',
              value: completedCount.toString(),
              icon: Icons.check_circle_outline,
              color: Colors.green,
              subtitle: 'Trong trang hiện tại',
            ),
            _buildStatCard(
              width: cardWidth,
              title: 'Đã hủy',
              value: cancelledCount.toString(),
              icon: Icons.cancel_outlined,
              color: Colors.red,
              subtitle: 'Trong trang hiện tại',
            ),
            _buildStatCard(
              width: cardWidth,
              title: 'Đơn GrabFood',
              value: foodCount.toString(),
              icon: Icons.restaurant_outlined,
              color: Colors.orange,
              subtitle: 'Trong trang hiện tại',
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required double width,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    String? subtitle,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 23),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TÌM KIẾM VÀ BỘ LỌC
  // ==========================================

  Widget _buildFilterSection(OrderProvider provider) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tìm kiếm và bộ lọc',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 850;

              if (isWide) {
                return Row(
                  children: [
                    Expanded(flex: 2, child: _buildSearchField(provider)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatusFilter(provider)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildServiceFilter(provider)),
                    const SizedBox(width: 12),
                    _buildClearButton(provider),
                  ],
                );
              }

              return Column(
                children: [
                  _buildSearchField(provider),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildStatusFilter(provider)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildServiceFilter(provider)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _buildClearButton(provider),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(OrderProvider provider) {
    return TextField(
      controller: _searchController,
      onChanged: provider.setSearchQuery,
      decoration: InputDecoration(
        hintText: 'Mã đơn, khách hàng, tài xế, số điện thoại...',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildStatusFilter(OrderProvider provider) {
    return DropdownButtonFormField<String>(
      value: provider.statusFilter,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Trạng thái',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
      items: const [
        DropdownMenuItem(value: 'ALL', child: Text('Tất cả trạng thái')),
        DropdownMenuItem(value: 'COMPLETED', child: Text('Hoàn thành')),
        DropdownMenuItem(value: 'CANCELLED', child: Text('Đã hủy')),
        DropdownMenuItem(value: 'NO_DRIVER', child: Text('Không có tài xế')),
      ],
      onChanged: (value) {
        if (value != null) {
          provider.setStatusFilter(value);
        }
      },
    );
  }

  Widget _buildServiceFilter(OrderProvider provider) {
    return DropdownButtonFormField<String>(
      value: provider.serviceFilter,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Dịch vụ',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
      items: const [
        DropdownMenuItem(value: 'ALL', child: Text('Tất cả dịch vụ')),
        DropdownMenuItem(value: 'BIKE', child: Text('GrabBike')),
        DropdownMenuItem(value: 'CAR', child: Text('GrabCar')),
        DropdownMenuItem(value: 'FOOD', child: Text('GrabFood')),
        DropdownMenuItem(value: 'EXPRESS', child: Text('GrabExpress')),
      ],
      onChanged: (value) {
        if (value != null) {
          provider.setServiceFilter(value);
        }
      },
    );
  }

  Widget _buildClearButton(OrderProvider provider) {
    return OutlinedButton.icon(
      onPressed: () {
        _searchController.clear();
        provider.clearFilters();
      },
      icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
      label: const Text('Xóa bộ lọc'),
    );
  }

  // ==========================================
  // BẢNG DANH SÁCH ĐƠN HÀNG
  // ==========================================

  Widget _buildOrderTable(OrderProvider provider) {
    if (provider.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(60),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (provider.errorMessage != null) {
      return _buildError(provider);
    }

    if (provider.orders.isEmpty) {
      return _buildEmptyState('Chưa có đơn hàng nào.');
    }

    final orders = provider.filteredOrders;

    if (orders.isEmpty) {
      return _buildEmptyState('Không tìm thấy đơn hàng phù hợp với bộ lọc.');
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Danh sách đơn hàng',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  '${orders.length} đơn hàng',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              showCheckboxColumn: false,
              headingRowColor: WidgetStateProperty.all(Colors.grey.shade50),
              columns: const [
                DataColumn(label: Text('Mã đơn hàng')),
                DataColumn(label: Text('Khách hàng')),
                DataColumn(label: Text('Tài xế')),
                DataColumn(label: Text('Dịch vụ')),
                DataColumn(label: Text('Tổng tiền')),
                DataColumn(label: Text('Trạng thái')),
                DataColumn(label: Text('Ngày đặt')),
                DataColumn(label: Text('Thao tác')),
              ],
              rows: orders.map((order) {
                return DataRow(
                  onSelectChanged: (_) => _openOrderDetail(order),
                  cells: [
                    DataCell(
                      Text(
                        order.maDon,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1565C0),
                        ),
                      ),
                    ),
                    DataCell(
                      SizedBox(
                        width: 150,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.tenKhachHang ?? 'Không có dữ liệu',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              order.sdtKhachHang ?? '',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    DataCell(
                      SizedBox(
                        width: 140,
                        child: Text(
                          order.tenTaiXe ?? 'Chưa có tài xế',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    DataCell(_buildServiceLabel(order.maDichVu)),
                    DataCell(
                      Text(
                        '${_formatMoney(order.tongTien)} đ',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DataCell(_buildStatusBadge(order.trangThai)),
                    DataCell(Text(_formatDate(order.thoiGianDat))),
                    DataCell(
                      IconButton(
                        tooltip: 'Xem chi tiết',
                        icon: const Icon(
                          Icons.visibility_outlined,
                          color: Color(0xFF1565C0),
                        ),
                        onPressed: () => _openOrderDetail(order),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ==========================================
  // TRẠNG THÁI VÀ DỊCH VỤ
  // ==========================================

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;

    switch (status) {
      case 'COMPLETED':
        color = Colors.green;
        label = 'Hoàn thành';
        break;
      case 'CANCELLED':
        color = Colors.red;
        label = 'Đã hủy';
        break;
      case 'NO_DRIVER':
        color = Colors.orange;
        label = 'Không có tài xế';
        break;
      default:
        color = Colors.blue;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildServiceLabel(String service) {
    final Map<String, String> labels = {
      'BIKE': 'GrabBike',
      'CAR': 'GrabCar',
      'FOOD': 'GrabFood',
      'EXPRESS': 'GrabExpress',
    };

    final Map<String, Color> colors = {
      'BIKE': Colors.blue,
      'CAR': Colors.indigo,
      'FOOD': Colors.orange,
      'EXPRESS': Colors.teal,
    };

    final color = colors[service] ?? Colors.grey;

    return Text(
      labels[service] ?? service,
      style: TextStyle(color: color, fontWeight: FontWeight.w600),
    );
  }

  // ==========================================
  // PHÂN TRANG
  // ==========================================

  Widget _buildPagination(OrderProvider provider) {
    final pagination = provider.pagination!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Tổng ${pagination.total} đơn hàng'
          ' • Trang ${pagination.page}/${pagination.totalPages}',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
        Row(
          children: [
            IconButton(
              tooltip: 'Trang trước',
              onPressed: provider.currentPage > 1
                  ? provider.previousPage
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              '${provider.currentPage}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            IconButton(
              tooltip: 'Trang tiếp theo',
              onPressed: provider.currentPage < provider.totalPages
                  ? provider.nextPage
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================
  // TRẠNG THÁI RỖNG VÀ LỖI
  // ==========================================

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(50),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(message, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _buildError(OrderProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.red.shade100),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 42),
          const SizedBox(height: 12),
          Text(
            provider.errorMessage ?? 'Đã xảy ra lỗi.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => provider.refresh(),
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ĐIỀU HƯỚNG CHI TIẾT
  // ==========================================

  void _openOrderDetail(OrderModel order) {
    context.go('/orders/${order.donDichVuId}');
  }

  // ==========================================
  // ĐỊNH DẠNG DỮ LIỆU
  // ==========================================

  String _formatMoney(double value) {
    return value
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.');
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '—';

    final localDate = date.toLocal();

    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final year = localDate.year;

    return '$day/$month/$year';
  }
}
