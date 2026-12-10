import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../models/order_model.dart';
import '../providers/order_provider.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<OrderProvider>().fetchOrderDetail(widget.orderId);
    });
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
              _buildHeader(context),
              const SizedBox(height: 24),
              if (provider.isDetailLoading)
                const Padding(
                  padding: EdgeInsets.all(80),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (provider.detailErrorMessage != null)
                _buildError(provider)
              else if (provider.selectedOrder == null)
                _buildEmpty()
              else
                _buildContent(provider.selectedOrder!),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Quay lại',
          onPressed: () {
            context.read<OrderProvider>().clearSelectedOrder();
            context.go('/orders');
          },
          icon: const Icon(Icons.arrow_back),
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Chi tiết đơn hàng',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 5),
              Text(
                'Thông tin chi tiết và lịch sử giao dịch của đơn hàng.',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // NỘI DUNG CHI TIẾT
  // ==========================================

  Widget _buildContent(OrderModel order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildOrderOverview(order),
        const SizedBox(height: 20),
        _buildPeopleSection(order),
        const SizedBox(height: 20),
        _buildTripSection(order),
        const SizedBox(height: 20),
        if (order.maDichVu == 'FOOD') ...[
          _buildFoodSection(order),
          const SizedBox(height: 20),
        ],
        _buildPaymentSection(order),
        if (order.trangThai == 'CANCELLED') ...[
          const SizedBox(height: 20),
          _buildCancellationSection(order),
        ],
        const SizedBox(height: 20),
        _buildTimelineSection(order),
      ],
    );
  }

  // ==========================================
  // TỔNG QUAN ĐƠN HÀNG
  // ==========================================

  Widget _buildOrderOverview(OrderModel order) {
    return _buildSection(
      title: 'Thông tin đơn hàng',
      icon: Icons.receipt_long_outlined,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 650;

          return Wrap(
            spacing: 32,
            runSpacing: 22,
            children: [
              _infoItem(
                'Mã đơn hàng',
                order.maDon,
                width: isWide ? 250 : constraints.maxWidth,
                valueColor: const Color(0xFF1565C0),
              ),
              _infoItem(
                'ID đơn hàng',
                order.donDichVuId,
                width: isWide ? 180 : constraints.maxWidth,
              ),
              _infoItem(
                'Dịch vụ',
                _serviceName(order.maDichVu),
                width: isWide ? 180 : constraints.maxWidth,
              ),
              SizedBox(
                width: isWide ? 180 : constraints.maxWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Trạng thái'),
                    const SizedBox(height: 7),
                    _statusBadge(order.trangThai),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ==========================================
  // KHÁCH HÀNG VÀ TÀI XẾ
  // ==========================================

  Widget _buildPeopleSection(OrderModel order) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;
        final cardWidth = isWide
            ? (constraints.maxWidth - 16) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: cardWidth,
              child: _buildPersonCard(
                title: 'Khách hàng',
                icon: Icons.person_outline,
                name: order.tenKhachHang ?? 'Không có dữ liệu',
                details: [
                  _DetailLine('ID khách hàng', order.khachHangId),
                  _DetailLine('Số điện thoại', order.sdtKhachHang ?? '—'),
                  _DetailLine('Email', order.emailKhachHang ?? '—'),
                ],
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildPersonCard(
                title: 'Tài xế',
                icon: Icons.delivery_dining_outlined,
                name: order.tenTaiXe ?? 'Chưa có tài xế',
                details: [
                  _DetailLine('ID tài xế', order.taiXeId ?? '—'),
                  _DetailLine('Số điện thoại', order.sdtTaiXe ?? '—'),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPersonCard({
    required String title,
    required IconData icon,
    required String name,
    required List<_DetailLine> details,
  }) {
    return _buildSection(
      title: title,
      icon: icon,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          ...details.map((item) => _infoRow(item.label, item.value)),
        ],
      ),
    );
  }

  // ==========================================
  // THÔNG TIN CHUYẾN ĐI VÀ CHI PHÍ
  // ==========================================

  Widget _buildTripSection(OrderModel order) {
    return _buildSection(
      title: 'Thông tin chuyến đi và chi phí',
      icon: Icons.route_outlined,
      child: Column(
        children: [
          _infoRow('Điểm đón', order.diaChiDon ?? '—'),
          _infoRow('Điểm đến', order.diaChiDen ?? '—'),
          _infoRow(
            'Khoảng cách',
            order.khoangCachKm == null
                ? '—'
                : '${order.khoangCachKm!.toStringAsFixed(2)} km',
          ),
          const Divider(height: 28),
          _infoRow('Giá cơ bản', _money(order.giaCoBan)),
          _infoRow('Giá mỗi km', _money(order.giaMoiKm)),
          _infoRow('Phí dịch vụ', _money(order.phiDichVu)),
          const Divider(height: 28),
          _infoRow(
            'Tổng tiền',
            _money(order.tongTien),
            isBold: true,
            valueColor: const Color(0xFF1565C0),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // THÔNG TIN GRABFOOD
  // ==========================================

  Widget _buildFoodSection(OrderModel order) {
    return _buildSection(
      title: 'Thông tin GrabFood',
      icon: Icons.restaurant_outlined,
      child: Column(
        children: [
          _infoRow('ID nhà hàng', order.nhaHangId ?? '—'),
          _infoRow('Trạng thái nhà hàng', order.trangThaiNhaHang ?? '—'),
          _infoRow(
            'Tạm tính món ăn',
            order.tamTinhFood == null ? '—' : _money(order.tamTinhFood!),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // THANH TOÁN
  // ==========================================

  Widget _buildPaymentSection(OrderModel order) {
    return _buildSection(
      title: 'Lịch sử thanh toán',
      icon: Icons.account_balance_wallet_outlined,
      child: order.thanhToan.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Đơn hàng chưa có bản ghi thanh toán.',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : Column(
              children: [
                for (int i = 0; i < order.thanhToan.length; i++) ...[
                  _buildPaymentItem(order.thanhToan[i], i + 1),
                  if (i != order.thanhToan.length - 1)
                    const Divider(height: 24),
                ],
              ],
            ),
    );
  }

  Widget _buildPaymentItem(OrderPaymentModel payment, int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Giao dịch $index',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        _infoRow('ID thanh toán', payment.thanhToanId),
        _infoRow('Phương thức', _paymentMethod(payment.phuongThuc)),
        _infoRow('Số tiền', _money(payment.soTien), isBold: true),
        _infoRow('Trạng thái', _paymentStatus(payment.trangThai)),
        _infoRow('Mã giao dịch', payment.maGiaoDichNgoai ?? '—'),
        _infoRow(
          'Thời gian thanh toán',
          _formatDateTime(payment.thoiGianThanhToan),
        ),
        _infoRow('Ngày tạo', _formatDateTime(payment.ngayTao)),
      ],
    );
  }

  // ==========================================
  // THÔNG TIN HỦY ĐƠN
  // ==========================================

  Widget _buildCancellationSection(OrderModel order) {
    return _buildSection(
      title: 'Thông tin hủy đơn',
      icon: Icons.cancel_outlined,
      child: Column(
        children: [
          _infoRow('Người hủy (ID)', order.nguoiHuyId ?? '—'),
          _infoRow('Lý do hủy', order.lyDoHuy ?? '—'),
          _infoRow('Thời gian hủy', _formatDateTime(order.thoiGianHuy)),
        ],
      ),
    );
  }

  // ==========================================
  // LỊCH SỬ THỜI GIAN
  // ==========================================

  Widget _buildTimelineSection(OrderModel order) {
    final events = [
      _TimelineEvent('Đặt đơn', order.thoiGianDat),
      _TimelineEvent('Tài xế nhận đơn', order.thoiGianNhan),
      _TimelineEvent('Bắt đầu chuyến đi', order.thoiGianBatDau),
      _TimelineEvent('Hoàn thành', order.thoiGianHoanThanh),
      if (order.trangThai == 'CANCELLED')
        _TimelineEvent('Hủy đơn', order.thoiGianHuy),
    ];

    final availableEvents = events
        .where((event) => event.date != null)
        .toList();

    return _buildSection(
      title: 'Lịch sử thời gian',
      icon: Icons.history,
      child: availableEvents.isEmpty
          ? const Text(
              'Chưa có thông tin thời gian.',
              style: TextStyle(color: Colors.grey),
            )
          : Column(
              children: [
                for (int i = 0; i < availableEvents.length; i++)
                  _buildTimelineItem(
                    availableEvents[i],
                    isLast: i == availableEvents.length - 1,
                  ),
              ],
            ),
    );
  }

  Widget _buildTimelineItem(_TimelineEvent event, {required bool isLast}) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                Container(
                  width: 11,
                  height: 11,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1565C0),
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: Colors.grey.shade300),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatDateTime(event.date),
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // WIDGET DÙNG CHUNG
  // ==========================================

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF1565C0), size: 21),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _infoItem(
    String label,
    String value, {
    required double width,
    Color? valueColor,
  }) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(label),
          const SizedBox(height: 7),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.w600, color: valueColor),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
    );
  }

  Widget _statusBadge(String status) {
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  // ==========================================
  // LỖI VÀ DỮ LIỆU TRỐNG
  // ==========================================

  Widget _buildError(OrderProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 45),
            const SizedBox(height: 12),
            Text(
              provider.detailErrorMessage ?? 'Không thể tải đơn hàng.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                provider.fetchOrderDetail(widget.orderId);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(50),
        child: Text('Không tìm thấy thông tin đơn hàng.'),
      ),
    );
  }

  // ==========================================
  // ĐỊNH DẠNG DỮ LIỆU
  // ==========================================

  String _serviceName(String service) {
    const labels = {
      'BIKE': 'GrabBike',
      'CAR': 'GrabCar',
      'FOOD': 'GrabFood',
      'EXPRESS': 'GrabExpress',
    };

    return labels[service] ?? service;
  }

  String _paymentMethod(String method) {
    switch (method) {
      case 'WALLET':
        return 'Ví điện tử';
      case 'CASH':
        return 'Tiền mặt';
      default:
        return method;
    }
  }

  String _paymentStatus(String status) {
    switch (status) {
      case 'PAID':
        return 'Đã thanh toán';
      case 'REFUNDED':
        return 'Đã hoàn tiền';
      default:
        return status;
    }
  }

  String _money(double value) {
    return '${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')} đ';
  }

  String _formatDateTime(DateTime? date) {
    if (date == null) return '—';

    final value = date.toLocal();

    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final year = value.year;
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    final second = value.second.toString().padLeft(2, '0');

    return '$day/$month/$year $hour:$minute:$second';
  }
}

class _DetailLine {
  final String label;
  final String value;

  const _DetailLine(this.label, this.value);
}

class _TimelineEvent {
  final String title;
  final DateTime? date;

  const _TimelineEvent(this.title, this.date);
}
