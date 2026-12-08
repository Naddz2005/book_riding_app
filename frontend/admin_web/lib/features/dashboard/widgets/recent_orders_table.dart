import 'package:flutter/material.dart';

import '../models/dashboard_order_model.dart';

class RecentOrdersTable extends StatelessWidget {
  final List<DashboardOrderModel> orders;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;

  const RecentOrdersTable({
    super.key,
    required this.orders,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EDF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Đơn hàng gần đây',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            '5 đơn hàng mới nhất trong hệ thống',
            style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 20),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (errorMessage != null)
            _buildError()
          else if (orders.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Center(
                child: Text(
                  'Chưa có đơn hàng nào.',
                  style: TextStyle(color: Color(0xFF64748B)),
                ),
              ),
            )
          else
            _buildTable(),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
        columnSpacing: 28,
        horizontalMargin: 12,
        columns: const [
          DataColumn(label: Text('Mã đơn hàng')),
          DataColumn(label: Text('Khách hàng')),
          DataColumn(label: Text('Tài xế')),
          DataColumn(label: Text('Dịch vụ')),
          DataColumn(label: Text('Tổng tiền')),
          DataColumn(label: Text('Trạng thái')),
          DataColumn(label: Text('Thời gian')),
        ],
        rows: orders.map((order) {
          return DataRow(
            cells: [
              DataCell(
                Text(
                  order.orderCode,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              DataCell(Text(order.customerName)),
              DataCell(Text(order.driverName)),
              DataCell(Text(order.serviceName)),
              DataCell(Text('${_formatMoney(order.totalAmount)} đ')),
              DataCell(_statusBadge(order.status)),
              DataCell(Text(_formatDate(order.createdAt))),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _statusBadge(String status) {
    final normalized = status.toUpperCase();

    Color color;
    String label;

    switch (normalized) {
      case 'COMPLETED':
      case 'HOAN_THANH':
        color = const Color(0xFF16A34A);
        label = 'Hoàn thành';
        break;
      case 'CANCELLED':
      case 'CANCELED':
      case 'DA_HUY':
        color = const Color(0xFFDC2626);
        label = 'Đã hủy';
        break;
      case 'PENDING':
      case 'CHO_XAC_NHAN':
        color = const Color(0xFFD97706);
        label = 'Chờ xử lý';
        break;
      case 'IN_PROGRESS':
      case 'DANG_THUC_HIEN':
        color = const Color(0xFF2563EB);
        label = 'Đang thực hiện';
        break;
      case 'NO_DRIVER':
        color = const Color(0xFF64748B);
        label = 'Không có tài xế';
        break;
      default:
        color = const Color(0xFF64748B);
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _formatMoney(double amount) {
    final value = amount.round().toString();
    final buffer = StringBuffer();

    for (int i = 0; i < value.length; i++) {
      if (i > 0 && (value.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(value[i]);
    }

    return buffer.toString();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '—';

    final local = date.toLocal();

    String twoDigits(int value) => value.toString().padLeft(2, '0');

    return '${twoDigits(local.day)}/${twoDigits(local.month)}/${local.year} '
        '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
  }
}
