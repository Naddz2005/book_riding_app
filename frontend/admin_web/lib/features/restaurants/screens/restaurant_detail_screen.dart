import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/restaurant_model.dart';
import '../providers/restaurant_provider.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final String restaurantId;

  const RestaurantDetailScreen({super.key, required this.restaurantId});

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<RestaurantProvider>().fetchRestaurantDetail(
        widget.restaurantId,
      );
    });
  }

  // =====================================================
  // 1. TRẠNG THÁI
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

  Widget _buildStatusBadge(String status) {
    final color = _getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _getStatusLabel(status),
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }

  // =====================================================
  // 2. ĐỊNH DẠNG NGÀY
  // =====================================================

  String _formatDate(DateTime? date) {
    if (date == null) return '—';

    final localDate = date.toLocal();

    return '${localDate.day.toString().padLeft(2, '0')}/'
        '${localDate.month.toString().padLeft(2, '0')}/'
        '${localDate.year} '
        '${localDate.hour.toString().padLeft(2, '0')}:'
        '${localDate.minute.toString().padLeft(2, '0')}';
  }

  // =====================================================
  // 3. THÔNG TIN CHI TIẾT
  // =====================================================

  Widget _buildInfoItem({
    required String label,
    required String value,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.blueGrey, size: 20),
            const SizedBox(width: 12),
          ],
          SizedBox(
            width: 145,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 18),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF1565C0)),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 28),
            ...children,
          ],
        ),
      ),
    );
  }

  // =====================================================
  // 4. CẬP NHẬT TRẠNG THÁI
  // =====================================================

  Future<void> _updateStatus(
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
      id: widget.restaurantId,
      status: newStatus,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Cập nhật trạng thái thành công.'
              : provider.errorMessage ?? 'Không thể cập nhật trạng thái.',
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  // =====================================================
  // 5. MENU TRẠNG THÁI
  // =====================================================

  Widget _buildStatusMenu(RestaurantModel restaurant) {
    return PopupMenuButton<String>(
      tooltip: 'Thay đổi trạng thái',
      onSelected: (status) {
        _updateStatus(restaurant, status);
      },
      itemBuilder: (context) => [
        if (restaurant.trangThai != 'OPEN')
          const PopupMenuItem(value: 'OPEN', child: Text('Mở cửa')),
        if (restaurant.trangThai != 'CLOSED')
          const PopupMenuItem(value: 'CLOSED', child: Text('Đóng cửa')),
        if (restaurant.trangThai != 'INACTIVE')
          const PopupMenuItem(
            value: 'INACTIVE',
            child: Text('Ngừng hoạt động'),
          ),
      ],
      child: OutlinedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Đổi trạng thái'),
      ),
    );
  }

  // =====================================================
  // 6. HIỂN THỊ ẢNH NHÀ HÀNG
  // =====================================================

  Widget _buildRestaurantImage(RestaurantModel restaurant) {
    final imageUrl = restaurant.anhDaiDien;

    if (imageUrl == null || imageUrl.trim().isEmpty) {
      return Container(
        height: 190,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.restaurant, size: 65, color: Colors.grey),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        imageUrl,
        height: 190,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 190,
            color: Colors.grey.shade100,
            child: const Center(
              child: Icon(
                Icons.broken_image_outlined,
                size: 55,
                color: Colors.grey,
              ),
            ),
          );
        },
      ),
    );
  }

  // =====================================================
  // 7. NỘI DUNG CHI TIẾT
  // =====================================================

  Widget _buildDetailContent(RestaurantModel restaurant) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ảnh và thông tin tổng quan
          Card(
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 600;

                  final image = SizedBox(
                    width: isWide ? 260 : double.infinity,
                    child: _buildRestaurantImage(restaurant),
                  );

                  final information = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurant.tenNhaHang,
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _buildStatusBadge(restaurant.trangThai),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 22),
                          const SizedBox(width: 6),
                          Text(
                            '${restaurant.diemDanhGia.toStringAsFixed(1)} / 5.0',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        restaurant.moTa?.isNotEmpty == true
                            ? restaurant.moTa!
                            : 'Chưa có mô tả nhà hàng.',
                        style: const TextStyle(color: Colors.grey, height: 1.5),
                      ),
                    ],
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        image,
                        const SizedBox(width: 24),
                        Expanded(child: information),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [image, const SizedBox(height: 20), information],
                  );
                },
              ),
            ),
          ),

          // Thông tin liên hệ
          _buildSection(
            title: 'Thông tin liên hệ',
            icon: Icons.contact_phone_outlined,
            children: [
              _buildInfoItem(
                label: 'Địa chỉ',
                value: restaurant.diaChi ?? '',
                icon: Icons.location_on_outlined,
              ),
              const Divider(height: 1),
              _buildInfoItem(
                label: 'Số điện thoại',
                value: restaurant.soDienThoai ?? '',
                icon: Icons.phone_outlined,
              ),
            ],
          ),

          // Thông tin quản lý
          _buildSection(
            title: 'Thông tin quản lý',
            icon: Icons.info_outline,
            children: [
              _buildInfoItem(
                label: 'Mã nhà hàng',
                value: restaurant.nhaHangId.toString(),
                icon: Icons.tag,
              ),
              const Divider(height: 1),
              _buildInfoItem(
                label: 'Trạng thái',
                value: _getStatusLabel(restaurant.trangThai),
                icon: Icons.toggle_on_outlined,
              ),
              const Divider(height: 1),
              _buildInfoItem(
                label: 'Ngày tạo',
                value: _formatDate(restaurant.ngayTao),
                icon: Icons.calendar_today_outlined,
              ),
            ],
          ),

          // Tọa độ
          _buildSection(
            title: 'Vị trí nhà hàng',
            icon: Icons.map_outlined,
            children: [
              _buildInfoItem(
                label: 'Vĩ độ',
                value: restaurant.latitude?.toString() ?? 'Chưa có dữ liệu',
                icon: Icons.explore_outlined,
              ),
              const Divider(height: 1),
              _buildInfoItem(
                label: 'Kinh độ',
                value: restaurant.longitude?.toString() ?? 'Chưa có dữ liệu',
                icon: Icons.explore_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =====================================================
  // 8. BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Consumer<RestaurantProvider>(
      builder: (context, provider, child) {
        final restaurant = provider.selectedRestaurant;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          body: SafeArea(
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 18,
                  ),
                  color: Colors.white,
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Quay lại',
                        onPressed: () {
                          context.go('/restaurants');
                        },
                        icon: const Icon(Icons.arrow_back),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Chi tiết nhà hàng',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Thông tin chi tiết nhà hàng trong hệ thống.',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tải lại',
                        onPressed: provider.isDetailLoading
                            ? null
                            : () => provider.fetchRestaurantDetail(
                                widget.restaurantId,
                              ),
                        icon: const Icon(Icons.refresh),
                      ),
                      if (restaurant != null) _buildStatusMenu(restaurant),
                    ],
                  ),
                ),

                // Content
                Expanded(
                  child: provider.isDetailLoading
                      ? const Center(child: CircularProgressIndicator())
                      : provider.detailErrorMessage != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  size: 50,
                                  color: Colors.red,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  provider.detailErrorMessage!,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: () =>
                                      provider.fetchRestaurantDetail(
                                        widget.restaurantId,
                                      ),
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Thử lại'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : restaurant == null
                      ? const Center(
                          child: Text('Không tìm thấy thông tin nhà hàng.'),
                        )
                      : _buildDetailContent(restaurant),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
