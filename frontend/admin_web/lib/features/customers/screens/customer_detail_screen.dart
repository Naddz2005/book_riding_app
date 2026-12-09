import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/customer_model.dart';
import '../providers/customer_provider.dart';

class CustomerDetailScreen extends StatefulWidget {
  final String customerId;

  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<CustomerProvider>().fetchCustomerDetail(widget.customerId);
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Chưa có thông tin';

    final value = date.toLocal();

    String two(int number) => number.toString().padLeft(2, '0');

    return '${two(value.day)}/${two(value.month)}/${value.year}';
  }

  String _genderLabel(String? gender) {
    switch (gender) {
      case 'NAM':
        return 'Nam';
      case 'NU':
        return 'Nữ';
      case 'KHAC':
        return 'Khác';
      default:
        return 'Chưa cập nhật';
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'ACTIVE':
        return Colors.green;
      case 'LOCKED':
        return Colors.red;
      case 'PENDING':
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'ACTIVE':
        return 'Hoạt động';
      case 'LOCKED':
        return 'Đã khóa';
      case 'PENDING':
        return 'Chờ xử lý';
      default:
        return status;
    }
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

  Widget _buildDetail(CustomerModel customer) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => context.go('/customers'),
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Quay lại',
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Chi tiết khách hàng',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  context.read<CustomerProvider>().fetchCustomerDetail(
                    widget.customerId,
                  );
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Làm mới'),
              ),
            ],
          ),
          const SizedBox(height: 24),

          Card(
            color: Colors.white,
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: const Color(0xFFE3F2FD),
                    backgroundImage:
                        customer.anhDaiDien != null &&
                            customer.anhDaiDien!.isNotEmpty
                        ? NetworkImage(customer.anhDaiDien!)
                        : null,
                    child:
                        customer.anhDaiDien == null ||
                            customer.anhDaiDien!.isEmpty
                        ? Text(
                            customer.hoTen.isNotEmpty
                                ? customer.hoTen[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 26,
                              color: Color(0xFF1565C0),
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.hoTen,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text('@${customer.tenDangNhap}'),
                        const SizedBox(height: 10),
                        _statusChip(customer.trangThai),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),
          _buildActionButtons(customer),

          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              final personalInfo = _infoCard(
                title: 'Thông tin cá nhân',
                icon: Icons.person_outline,
                children: [
                  _infoRow('Mã khách hàng', customer.khachHangId),
                  _infoRow('Họ và tên', customer.hoTen),
                  _infoRow('Ngày sinh', _formatDate(customer.ngaySinh)),
                  _infoRow('Giới tính', _genderLabel(customer.gioiTinh)),
                  _infoRow('Số điện thoại', customer.soDienThoai),
                  _infoRow('Email', customer.email ?? ''),
                ],
              );

              final accountInfo = _infoCard(
                title: 'Thông tin tài khoản',
                icon: Icons.account_circle_outlined,
                children: [
                  _infoRow('Mã tài khoản', customer.taiKhoanId),
                  _infoRow('Tên đăng nhập', customer.tenDangNhap),
                  _infoRow(
                    'Trạng thái tài khoản',
                    _statusLabel(customer.trangThai),
                  ),
                  _infoRow(
                    'Ngày tạo tài khoản',
                    _formatDate(customer.ngayTaoTaiKhoan),
                  ),
                  _infoRow('Ngày tạo hồ sơ', _formatDate(customer.ngayTaoHoSo)),
                ],
              );

              if (constraints.maxWidth >= 850) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: personalInfo),
                    const SizedBox(width: 20),
                    Expanded(child: accountInfo),
                  ],
                );
              }

              return Column(children: [personalInfo, accountInfo]);
            },
          ),
        ],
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
      final message = await action(widget.customerId);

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

  Widget _buildActionButtons(CustomerModel customer) {
    final provider = context.watch<CustomerProvider>();

    late final Widget actionButton;

    if (customer.trangThai == 'ACTIVE') {
      actionButton = ElevatedButton.icon(
        onPressed: provider.isActionLoading
            ? null
            : () => _confirmAction(
                title: 'Khóa tài khoản khách hàng',
                content:
                    'Bạn có chắc chắn muốn khóa tài khoản của ${customer.hoTen}?',
                action: context.read<CustomerProvider>().lockCustomer,
              ),
        icon: const Icon(Icons.lock_outline),
        label: const Text('Khóa tài khoản'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
      );
    } else if (customer.trangThai == 'LOCKED') {
      actionButton = ElevatedButton.icon(
        onPressed: provider.isActionLoading
            ? null
            : () => _confirmAction(
                title: 'Mở khóa tài khoản khách hàng',
                content:
                    'Bạn có chắc chắn muốn mở khóa tài khoản của ${customer.hoTen}?',
                action: context.read<CustomerProvider>().unlockCustomer,
              ),
        icon: const Icon(Icons.lock_open),
        label: const Text('Mở khóa tài khoản'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
      );
    } else {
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
            Wrap(spacing: 12, runSpacing: 12, children: [actionButton]),
            if (provider.isActionLoading) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              const Text('Đang cập nhật tài khoản...'),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerProvider>();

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
                context.read<CustomerProvider>().fetchCustomerDetail(
                  widget.customerId,
                );
              },
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    final customer = provider.selectedCustomer;

    if (customer == null) {
      return const Center(child: Text('Không tìm thấy thông tin khách hàng.'));
    }

    return Container(
      color: const Color(0xFFF4F7FB),
      child: _buildDetail(customer),
    );
  }
}
