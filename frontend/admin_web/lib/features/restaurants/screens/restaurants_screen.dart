import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/restaurant_model.dart';
import '../providers/restaurant_provider.dart';

class RestaurantsScreen extends StatefulWidget {
  const RestaurantsScreen({super.key});

  @override
  State<RestaurantsScreen> createState() => _RestaurantsScreenState();
}

class _RestaurantsScreenState extends State<RestaurantsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<RestaurantProvider>().fetchRestaurants(page: 1);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // =====================================================
  // 1. MÀU SẮC TRẠNG THÁI
  // =====================================================

  Color _getStatusColor(String status) {
    switch (status) {
      case 'OPEN':
        return Colors.green;
      case 'CLOSED':
        return Colors.orange;
      case 'INACTIVE':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'OPEN':
        return 'Đang mở cửa';
      case 'CLOSED':
        return 'Đã đóng cửa';
      case 'INACTIVE':
        return 'Ngừng hoạt động';
      default:
        return 'Không xác định';
    }
  }

  // =====================================================
  // 2. ĐỊNH DẠNG NGÀY
  // =====================================================

  String _formatDate(DateTime? date) {
    if (date == null) return '—';

    final localDate = date.toLocal();

    return '${localDate.day.toString().padLeft(2, '0')}/'
        '${localDate.month.toString().padLeft(2, '0')}/'
        '${localDate.year}';
  }

  // =====================================================
  // 3. THẺ THỐNG KÊ
  // =====================================================

  Widget _buildStatCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Card(
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 25),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      value.toString(),
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // 4. TÌM KIẾM
  // =====================================================

  Future<void> _search(RestaurantProvider provider) async {
    await provider.searchRestaurants(_searchController.text);
  }

  // =====================================================
  // 5. XÁC NHẬN CẬP NHẬT TRẠNG THÁI
  // =====================================================

  Future<void> _confirmUpdateStatus(
    RestaurantModel restaurant,
    String newStatus,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xác nhận thay đổi trạng thái'),
          content: Text(
            'Bạn có chắc chắn muốn chuyển nhà hàng '
            '"${restaurant.tenNhaHang}" sang trạng thái '
            '"${_getStatusLabel(newStatus)}" không?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Xác nhận'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<RestaurantProvider>();

    final success = await provider.updateRestaurantStatus(
      id: restaurant.nhaHangId.toString(),
      status: newStatus,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Cập nhật trạng thái nhà hàng thành công.'
              : provider.errorMessage ??
                    'Không thể cập nhật trạng thái nhà hàng.',
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  // =====================================================
  // 6. MENU THAY ĐỔI TRẠNG THÁI
  // =====================================================

  Widget _buildStatusMenu(RestaurantModel restaurant) {
    return PopupMenuButton<String>(
      tooltip: 'Thay đổi trạng thái',
      icon: const Icon(Icons.more_vert),
      onSelected: (status) {
        _confirmUpdateStatus(restaurant, status);
      },
      itemBuilder: (context) => [
        if (restaurant.trangThai != 'OPEN')
          const PopupMenuItem(
            value: 'OPEN',
            child: Row(
              children: [
                Icon(Icons.check_circle_outline, color: Colors.green),
                SizedBox(width: 10),
                Text('Mở cửa'),
              ],
            ),
          ),
        if (restaurant.trangThai != 'CLOSED')
          const PopupMenuItem(
            value: 'CLOSED',
            child: Row(
              children: [
                Icon(Icons.pause_circle_outline, color: Colors.orange),
                SizedBox(width: 10),
                Text('Đóng cửa'),
              ],
            ),
          ),
        if (restaurant.trangThai != 'INACTIVE')
          const PopupMenuItem(
            value: 'INACTIVE',
            child: Row(
              children: [
                Icon(Icons.block, color: Colors.red),
                SizedBox(width: 10),
                Text('Ngừng hoạt động'),
              ],
            ),
          ),
      ],
    );
  }

  // =====================================================
  // 7. BADGE TRẠNG THÁI
  // =====================================================

  Widget _buildStatusBadge(String status) {
    final color = _getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _getStatusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // =====================================================
  // 8. BẢNG DANH SÁCH NHÀ HÀNG
  // =====================================================

  Widget _buildRestaurantTable(RestaurantProvider provider) {
    if (provider.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(50),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (provider.errorMessage != null && provider.restaurants.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 45),
            const SizedBox(height: 12),
            Text(provider.errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: provider.refreshRestaurants,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (provider.restaurants.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.restaurant_outlined, size: 48, color: Colors.grey),
              SizedBox(height: 12),
              Text(
                'Không tìm thấy nhà hàng nào.',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
        columns: const [
          DataColumn(label: Text('ID')),
          DataColumn(label: Text('Tên nhà hàng')),
          DataColumn(label: Text('Địa chỉ')),
          DataColumn(label: Text('Số điện thoại')),
          DataColumn(label: Text('Đánh giá')),
          DataColumn(label: Text('Trạng thái')),
          DataColumn(label: Text('Ngày tạo')),
          DataColumn(label: Text('Thao tác')),
        ],
        rows: provider.restaurants.map((restaurant) {
          return DataRow(
            cells: [
              DataCell(Text(restaurant.nhaHangId.toString())),
              DataCell(
                SizedBox(
                  width: 180,
                  child: Text(
                    restaurant.tenNhaHang,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              DataCell(
                SizedBox(
                  width: 200,
                  child: Text(
                    restaurant.diaChi ?? '—',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              DataCell(Text(restaurant.soDienThoai ?? '—')),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 18),
                    const SizedBox(width: 4),
                    Text(restaurant.diemDanhGia.toStringAsFixed(1)),
                  ],
                ),
              ),
              DataCell(_buildStatusBadge(restaurant.trangThai)),
              DataCell(Text(_formatDate(restaurant.ngayTao))),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Xem chi tiết',
                      icon: const Icon(
                        Icons.visibility_outlined,
                        color: Colors.blue,
                      ),
                      onPressed: () {
                        context.go('/restaurants/${restaurant.nhaHangId}');
                      },
                    ),
                    _buildStatusMenu(restaurant),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // =====================================================
  // 9. PHÂN TRANG
  // =====================================================

  Widget _buildPagination(RestaurantProvider provider) {
    if (provider.totalRestaurants == 0) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              'Tổng ${provider.totalRestaurants} nhà hàng'
              ' • Trang ${provider.currentPage}/${provider.totalPages}',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          Row(
            children: [
              IconButton(
                tooltip: 'Trang trước',
                onPressed: provider.hasPreviousPage && !provider.isLoading
                    ? provider.previousPage
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              IconButton(
                tooltip: 'Trang sau',
                onPressed: provider.hasNextPage && !provider.isLoading
                    ? provider.nextPage
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =====================================================
  // 10. BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Consumer<RestaurantProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Quản lý nhà hàng',
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Theo dõi và quản lý trạng thái nhà hàng.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Làm mới',
                        onPressed: provider.isLoading
                            ? null
                            : provider.refreshRestaurants,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Statistics
                  Row(
                    children: [
                      _buildStatCard(
                        title: 'Tổng nhà hàng',
                        value: provider.totalRestaurants,
                        icon: Icons.restaurant,
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        title: 'Đang mở cửa',
                        value: provider.openCount,
                        icon: Icons.check_circle_outline,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        title: 'Đã đóng cửa',
                        value: provider.closedCount,
                        icon: Icons.pause_circle_outline,
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        title: 'Ngừng hoạt động',
                        value: provider.inactiveCount,
                        icon: Icons.block,
                        color: Colors.red,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Search and filter
                  Card(
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SizedBox(
                            width: 320,
                            child: TextField(
                              controller: _searchController,
                              textInputAction: TextInputAction.search,
                              onSubmitted: (_) => _search(provider),
                              decoration: InputDecoration(
                                hintText: 'Tìm theo tên nhà hàng...',
                                prefixIcon: const Icon(Icons.search),
                                suffixIcon: IconButton(
                                  tooltip: 'Tìm kiếm',
                                  onPressed: () => _search(provider),
                                  icon: const Icon(Icons.arrow_forward),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 12,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 210,
                            child: DropdownButtonFormField<String>(
                              value: provider.statusFilter,
                              decoration: InputDecoration(
                                labelText: 'Trạng thái',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'ALL',
                                  child: Text('Tất cả trạng thái'),
                                ),
                                DropdownMenuItem(
                                  value: 'OPEN',
                                  child: Text('Đang mở cửa'),
                                ),
                                DropdownMenuItem(
                                  value: 'CLOSED',
                                  child: Text('Đã đóng cửa'),
                                ),
                                DropdownMenuItem(
                                  value: 'INACTIVE',
                                  child: Text('Ngừng hoạt động'),
                                ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  provider.setStatusFilter(value);
                                }
                              },
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              _searchController.clear();
                              provider.clearFilters();
                            },
                            icon: const Icon(Icons.filter_alt_off),
                            label: const Text('Xóa bộ lọc'),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Table
                  Expanded(
                    child: Card(
                      elevation: 1,
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Danh sách nhà hàng',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${provider.restaurants.length} kết quả',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          Expanded(
                            child: SingleChildScrollView(
                              child: _buildRestaurantTable(provider),
                            ),
                          ),
                          const Divider(height: 1),
                          _buildPagination(provider),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
