import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/driver_model.dart';
import '../providers/driver_provider.dart';

class DriverDetailScreen extends StatefulWidget {
  final String driverId;

  const DriverDetailScreen({super.key, required this.driverId});

  @override
  State<DriverDetailScreen> createState() => _DriverDetailScreenState();
}

class _DriverDetailScreenState extends State<DriverDetailScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<DriverProvider>().fetchDriverDetail(widget.driverId);
    });
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'APPROVED':
      case 'ACTIVE':
        return Colors.green;
      case 'PENDING':
        return Colors.orange;
      case 'REJECTED':
      case 'LOCKED':
      case 'SUSPENDED':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'APPROVED':
        return 'Đã duyệt';
      case 'PENDING':
        return 'Chờ duyệt';
      case 'REJECTED':
        return 'Bị từ chối';
      case 'SUSPENDED':
        return 'Tạm khóa';
      case 'ACTIVE':
        return 'Hoạt động';
      case 'LOCKED':
        return 'Đã khóa';
      default:
        return status;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Chưa có thông tin';

    final value = date.toLocal();

    String two(int number) => number.toString().padLeft(2, '0');

    return '${two(value.day)}/${two(value.month)}/${value.year} '
        '${two(value.hour)}:${two(value.minute)}';
  }

  Widget _statusChip(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }

  Future<void> _confirmAction({
    required String title,
    required String content,
    required Future<String> Function(String) action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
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

    try {
      final message = await action(widget.driverId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildActionButtons(DriverModel driver) {
    final provider = context.watch<DriverProvider>();
    final status = driver.trangThaiHoSo;

    final buttons = <Widget>[];

    if (status == 'PENDING') {
      buttons.add(
        ElevatedButton.icon(
          onPressed: provider.isActionLoading
              ? null
              : () => _confirmAction(
                  title: 'Duyệt hồ sơ tài xế',
                  content:
                      'Bạn có chắc chắn muốn duyệt hồ sơ của ${driver.hoTen}?',
                  action: context.read<DriverProvider>().approveDriver,
                ),
          icon: const Icon(Icons.check_circle_outline),
          label: const Text('Duyệt hồ sơ'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
        ),
      );

      buttons.add(
        OutlinedButton.icon(
          onPressed: provider.isActionLoading
              ? null
              : () => _confirmAction(
                  title: 'Từ chối hồ sơ tài xế',
                  content:
                      'Bạn có chắc chắn muốn từ chối hồ sơ của ${driver.hoTen}?',
                  action: context.read<DriverProvider>().rejectDriver,
                ),
          icon: const Icon(Icons.cancel_outlined),
          label: const Text('Từ chối hồ sơ'),
          style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
        ),
      );
    } else if (status == 'APPROVED') {
      buttons.add(
        ElevatedButton.icon(
          onPressed: provider.isActionLoading
              ? null
              : () => _confirmAction(
                  title: 'Tạm khóa tài xế',
                  content:
                      'Bạn có chắc chắn muốn tạm khóa tài khoản tài xế ${driver.hoTen}?',
                  action: context.read<DriverProvider>().suspendDriver,
                ),
          icon: const Icon(Icons.lock_outline),
          label: const Text('Tạm khóa tài xế'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
        ),
      );
    } else if (status == 'SUSPENDED') {
      buttons.add(
        ElevatedButton.icon(
          onPressed: provider.isActionLoading
              ? null
              : () => _confirmAction(
                  title: 'Mở khóa tài xế',
                  content:
                      'Bạn có chắc chắn muốn mở khóa tài xế ${driver.hoTen}?',
                  action: context.read<DriverProvider>().unsuspendDriver,
                ),
          icon: const Icon(Icons.lock_open),
          label: const Text('Mở khóa tài xế'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
        ),
      );
    }

    if (buttons.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      color: Colors.white,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Thao tác quản lý',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Wrap(spacing: 12, runSpacing: 12, children: buttons),
            if (provider.isActionLoading) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              const Text('Đang cập nhật trạng thái tài xế...'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      color: Colors.white,
      elevation: 0,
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

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(label, style: const TextStyle(color: Colors.blueGrey)),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value.isEmpty ? 'Chưa cập nhật' : value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetail(DriverModel driver) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  context.go('/drivers');
                },
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Quay lại',
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Chi tiết tài xế',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  context.read<DriverProvider>().fetchDriverDetail(
                    widget.driverId,
                  );
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Làm mới'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildActionButtons(driver),
          const SizedBox(height: 20),
          Card(
            color: Colors.white,
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: const Color(0xFFE3F2FD),
                    child: Text(
                      driver.hoTen.isNotEmpty
                          ? driver.hoTen[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        fontSize: 26,
                        color: Color(0xFF1565C0),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          driver.hoTen,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text('@${driver.tenDangNhap}'),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _statusChip(driver.trangThaiHoSo),
                            _statusChip(driver.trangThaiTaiKhoan),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 850;

              final personalInfo = _infoCard(
                title: 'Thông tin tài xế',
                icon: Icons.person_outline,
                children: [
                  _infoRow('Mã tài xế', driver.taiXeId),
                  _infoRow('Họ và tên', driver.hoTen),
                  _infoRow('Giấy phép lái xe', driver.soGiayPhepLaiXe),
                  _infoRow('Số điện thoại', driver.soDienThoai),
                  _infoRow('Email', driver.email ?? ''),
                ],
              );

              final accountInfo = _infoCard(
                title: 'Thông tin tài khoản',
                icon: Icons.account_circle_outlined,
                children: [
                  _infoRow('Mã tài khoản', driver.taiKhoanId),
                  _infoRow('Tên đăng nhập', driver.tenDangNhap),
                  _infoRow(
                    'Trạng thái tài khoản',
                    _statusLabel(driver.trangThaiTaiKhoan),
                  ),
                  _infoRow(
                    'Ngày tạo tài khoản',
                    _formatDate(driver.ngayTaoTaiKhoan),
                  ),
                  _infoRow('Ngày tạo hồ sơ', _formatDate(driver.ngayTao)),
                ],
              );

              final activityInfo = _infoCard(
                title: 'Hoạt động và đánh giá',
                icon: Icons.analytics_outlined,
                children: [
                  _infoRow(
                    'Trạng thái trực tuyến',
                    driver.dangOnline ? 'Đang trực tuyến' : 'Ngoại tuyến',
                  ),
                  _infoRow(
                    'Nhận chuyến',
                    driver.dangNhanChuyen
                        ? 'Đang nhận chuyến'
                        : 'Không nhận chuyến',
                  ),
                  _infoRow(
                    'Chuyến hoàn thành',
                    driver.tongChuyenThanhCong.toString(),
                  ),
                  _infoRow(
                    'Điểm đánh giá',
                    '${driver.diemDanhGia.toStringAsFixed(2)} / 5.00',
                  ),
                ],
              );

              if (isWide) {
                return Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: personalInfo),
                        const SizedBox(width: 20),
                        Expanded(child: accountInfo),
                      ],
                    ),
                    activityInfo,
                  ],
                );
              }

              return Column(
                children: [personalInfo, accountInfo, activityInfo],
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DriverProvider>();

    if (provider.isDetailLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.detailErrorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 42),
            const SizedBox(height: 12),
            Text(provider.detailErrorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                context.read<DriverProvider>().fetchDriverDetail(
                  widget.driverId,
                );
              },
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    final driver = provider.selectedDriver;

    if (driver == null) {
      return const Center(child: Text('Không tìm thấy thông tin tài xế.'));
    }

    return Container(
      color: const Color(0xFFF4F7FB),
      child: _buildDetail(driver),
    );
  }
}
