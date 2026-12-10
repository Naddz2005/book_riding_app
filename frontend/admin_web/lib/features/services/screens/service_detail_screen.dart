import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/service_model.dart';
import '../providers/service_provider.dart';

import 'package:go_router/go_router.dart';

class ServiceDetailScreen extends StatefulWidget {
  final String serviceId;

  const ServiceDetailScreen({super.key, required this.serviceId});

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<ServiceProvider>().fetchServiceDetail(widget.serviceId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ServiceProvider>(
      builder: (context, provider, child) {
        final service = provider.selectedService;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FB),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, provider, service),
                const SizedBox(height: 24),
                if (provider.isDetailLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(60),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (provider.detailErrorMessage != null)
                  _buildError(provider)
                else if (service == null)
                  _buildError(provider)
                else
                  _buildContent(service),
              ],
            ),
          ),
        );
      },
    );
  }

  // ================= HEADER =================

  Widget _buildHeader(
    BuildContext context,
    ServiceProvider provider,
    ServiceModel? service,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: () {
            context.go('/services');
          },
          icon: const Icon(Icons.arrow_back),
          label: const Text('Quay lại danh sách'),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chi tiết dịch vụ',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Thông tin chi tiết của dịch vụ trong hệ thống.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Làm mới',
              onPressed: provider.isDetailLoading
                  ? null
                  : () => provider.fetchServiceDetail(
                      service?.loaiDichVuId ?? '',
                    ),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
      ],
    );
  }

  // ================= CONTENT =================

  Widget _buildContent(ServiceModel service) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // THÔNG TIN CHUNG
        _buildSection(
          title: 'Thông tin chung',
          icon: Icons.miscellaneous_services_outlined,
          child: Column(
            children: [
              _buildInfoRow('Mã dịch vụ', service.maDichVu),
              _buildInfoRow('Tên dịch vụ', service.tenDichVu),
              _buildInfoRow(
                'Mô tả',
                service.moTa?.isNotEmpty == true
                    ? service.moTa!
                    : 'Chưa có mô tả',
              ),
              _buildInfoRow(
                'Trạng thái',
                service.trangThai ? 'Đang hoạt động' : 'Ngừng hoạt động',
                valueWidget: _buildStatusBadge(service.trangThai),
              ),
              _buildInfoRow(
                'Ngày tạo',
                service.ngayTao != null
                    ? _formatDate(service.ngayTao!)
                    : 'Chưa có thông tin',
              ),
              _buildInfoRow('ID dịch vụ', service.loaiDichVuId),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // THÔNG TIN GIÁ
        _buildSection(
          title: 'Thông tin giá dịch vụ',
          icon: Icons.payments_outlined,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 600;

              final basePrice = _buildPriceCard(
                title: 'Giá cơ bản',
                value: _formatMoney(service.giaCoBan),
                icon: Icons.account_balance_wallet_outlined,
              );

              final pricePerKm = _buildPriceCard(
                title: 'Giá mỗi kilomet',
                value: _formatMoney(service.giaMoiKm),
                icon: Icons.route_outlined,
              );

              if (isNarrow) {
                return Column(
                  children: [basePrice, const SizedBox(height: 12), pricePerKm],
                );
              }

              return Row(
                children: [
                  Expanded(child: basePrice),
                  const SizedBox(width: 16),
                  Expanded(child: pricePerKm),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  // ================= SECTION =================

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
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
          const SizedBox(height: 18),
          const Divider(height: 1),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  // ================= INFO ROW =================

  Widget _buildInfoRow(String label, String value, {Widget? valueWidget}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 450;

          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 7),
                valueWidget ??
                    Text(
                      value,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 180,
                child: Text(label, style: const TextStyle(color: Colors.grey)),
              ),
              Expanded(
                child:
                    valueWidget ??
                    Text(
                      value,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ================= PRICE CARD =================

  Widget _buildPriceCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF1565C0), size: 25),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1565C0),
            ),
          ),
        ],
      ),
    );
  }

  // ================= STATUS =================

  Widget _buildStatusBadge(bool active) {
    final color = active ? Colors.green : Colors.orange;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          active ? 'Đang hoạt động' : 'Ngừng hoạt động',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  // ================= ERROR =================

  Widget _buildError(ServiceProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, size: 45, color: Colors.red),
          const SizedBox(height: 12),
          Text(
            provider.detailErrorMessage ?? 'Không tìm thấy thông tin dịch vụ.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              provider.fetchServiceDetail(widget.serviceId);
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  // ================= FORMAT =================

  String _formatMoney(double value) {
    return '${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')} đ';
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    String twoDigits(int value) => value.toString().padLeft(2, '0');

    return '${twoDigits(local.day)}/${twoDigits(local.month)}/${local.year} '
        '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
  }
}
