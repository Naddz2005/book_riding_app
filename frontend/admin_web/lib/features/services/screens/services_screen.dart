import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/service_model.dart';
import '../providers/service_provider.dart';

import 'package:go_router/go_router.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ServiceProvider>().fetchServices(page: 1);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ServiceProvider>(
      builder: (context, provider, child) {
        final services = provider.filteredServices;

        final activeCount = provider.services.where((e) => e.trangThai).length;
        final inactiveCount = provider.services
            .where((e) => !e.trangThai)
            .length;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FB),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, provider),
                const SizedBox(height: 24),

                // THỐNG KÊ
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final columns = width >= 1000
                        ? 3
                        : width >= 600
                        ? 2
                        : 1;

                    return GridView.count(
                      crossAxisCount: columns,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: columns == 1
                          ? 4.2
                          : columns == 2
                          ? 2.5
                          : 2.0,
                      children: [
                        _buildStatCard(
                          title: 'Tổng dịch vụ',
                          value: provider.totalServices.toString(),
                          icon: Icons.miscellaneous_services_outlined,
                          color: const Color(0xFF1565C0),
                        ),
                        _buildStatCard(
                          title: 'Đang hoạt động',
                          value: activeCount.toString(),
                          icon: Icons.check_circle_outline,
                          color: Colors.green,
                        ),
                        _buildStatCard(
                          title: 'Ngừng hoạt động',
                          value: inactiveCount.toString(),
                          icon: Icons.pause_circle_outline,
                          color: Colors.orange,
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 24),

                // BỘ LỌC
                _buildFilterSection(provider),

                const SizedBox(height: 20),

                // DANH SÁCH
                _buildServiceTable(provider, services),

                const SizedBox(height: 20),

                // PHÂN TRANG
                _buildPagination(provider),
              ],
            ),
          ),
        );
      },
    );
  }

  // ================= HEADER =================

  Widget _buildHeader(BuildContext context, ServiceProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 650;

        final title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quản lý dịch vụ',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Quản lý các dịch vụ BIKE, CAR, FOOD và EXPRESS.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        );

        final actions = Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            OutlinedButton.icon(
              onPressed: provider.isLoading
                  ? null
                  : () => provider.refreshServices(),
              icon: const Icon(Icons.refresh),
              label: const Text('Làm mới'),
            ),
            ElevatedButton.icon(
              onPressed: () => _showServiceDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Thêm dịch vụ'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 15,
                ),
              ),
            ),
          ],
        );

        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [title, const SizedBox(height: 16), actions],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: title),
            actions,
          ],
        );
      },
    );
  }

  // ================= STAT CARD =================

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 27),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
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
    );
  }

  // ================= FILTER =================

  Widget _buildFilterSection(ServiceProvider provider) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 650;

          final search = SizedBox(
            width: isNarrow ? double.infinity : 350,
            child: TextField(
              controller: _searchController,
              onChanged: provider.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Tìm theo mã hoặc tên dịch vụ...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          provider.setSearchQuery('');
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
              ),
            ),
          );

          final status = SizedBox(
            width: isNarrow ? double.infinity : 220,
            child: DropdownButtonFormField<String>(
              initialValue: provider.statusFilter,
              decoration: InputDecoration(
                labelText: 'Trạng thái',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 13,
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'ALL',
                  child: Text('Tất cả trạng thái'),
                ),
                DropdownMenuItem(
                  value: 'ACTIVE',
                  child: Text('Đang hoạt động'),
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
          );

          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                search,
                const SizedBox(height: 12),
                status,
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      _searchController.clear();
                      provider.clearFilters();
                    },
                    icon: const Icon(Icons.filter_alt_off),
                    label: const Text('Xóa bộ lọc'),
                  ),
                ),
              ],
            );
          }

          return Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              search,
              status,
              TextButton.icon(
                onPressed: () {
                  _searchController.clear();
                  provider.clearFilters();
                },
                icon: const Icon(Icons.filter_alt_off),
                label: const Text('Xóa bộ lọc'),
              ),
            ],
          );
        },
      ),
    );
  }

  // ================= SERVICE TABLE =================

  Widget _buildServiceTable(
    ServiceProvider provider,
    List<ServiceModel> services,
  ) {
    if (provider.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(50),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (provider.errorMessage != null) {
      return _buildMessage(
        icon: Icons.error_outline,
        message: provider.errorMessage!,
        action: () => provider.refreshServices(),
        actionText: 'Thử lại',
      );
    }

    if (services.isEmpty) {
      return _buildMessage(
        icon: Icons.miscellaneous_services_outlined,
        message: 'Không tìm thấy dịch vụ phù hợp.',
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Danh sách dịch vụ',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(height: 1),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
              columnSpacing: 35,
              horizontalMargin: 20,
              columns: const [
                DataColumn(label: Text('MÃ DỊCH VỤ')),
                DataColumn(label: Text('TÊN DỊCH VỤ')),
                DataColumn(label: Text('GIÁ CƠ BẢN')),
                DataColumn(label: Text('GIÁ / KM')),
                DataColumn(label: Text('TRẠNG THÁI')),
                DataColumn(label: Text('THAO TÁC')),
              ],
              rows: services.map((service) {
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        service.maDichVu,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1565C0),
                        ),
                      ),
                    ),
                    DataCell(
                      SizedBox(
                        width: 180,
                        child: Text(
                          service.tenDichVu,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    DataCell(Text(_formatMoney(service.giaCoBan))),
                    DataCell(Text(_formatMoney(service.giaMoiKm))),
                    DataCell(_buildStatusBadge(service.trangThai)),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Xem chi tiết',
                            onPressed: () {
                              context.go('/services/${service.loaiDichVuId}');
                            },
                            icon: const Icon(
                              Icons.visibility_outlined,
                              color: Colors.teal,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Chỉnh sửa',
                            onPressed: () {
                              _showServiceDialog(context, service: service);
                            },
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Color(0xFF1565C0),
                            ),
                          ),
                          IconButton(
                            tooltip: service.trangThai
                                ? 'Ngừng hoạt động'
                                : 'Kích hoạt',
                            onPressed: () {
                              _confirmToggleStatus(context, service, provider);
                            },
                            icon: Icon(
                              service.trangThai
                                  ? Icons.pause_circle_outline
                                  : Icons.play_circle_outline,
                              color: service.trangThai
                                  ? Colors.orange
                                  : Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ================= STATUS BADGE =================

  Widget _buildStatusBadge(bool active) {
    final color = active ? Colors.green : Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        active ? 'Đang hoạt động' : 'Ngừng hoạt động',
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ================= PAGINATION =================

  Widget _buildPagination(ServiceProvider provider) {
    if (provider.pagination == null) {
      return const SizedBox.shrink();
    }

    final totalPages = provider.totalPages;

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          'Tổng ${provider.totalServices} dịch vụ',
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(width: 20),
        IconButton(
          tooltip: 'Trang trước',
          onPressed: provider.currentPage > 1 && !provider.isLoading
              ? provider.previousPage
              : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          'Trang ${provider.currentPage} / $totalPages',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        IconButton(
          tooltip: 'Trang tiếp',
          onPressed: provider.currentPage < totalPages && !provider.isLoading
              ? provider.nextPage
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  // ================= EMPTY / ERROR MESSAGE =================

  Widget _buildMessage({
    required IconData icon,
    required String message,
    VoidCallback? action,
    String? actionText,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(45),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 45, color: Colors.grey),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          if (action != null) ...[
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: action,
              child: Text(actionText ?? 'Thử lại'),
            ),
          ],
        ],
      ),
    );
  }

  // ================= CREATE / EDIT DIALOG =================

  Future<void> _showServiceDialog(
    BuildContext context, {
    ServiceModel? service,
  }) async {
    final isEditing = service != null;

    final codeController = TextEditingController(text: service?.maDichVu ?? '');
    final nameController = TextEditingController(
      text: service?.tenDichVu ?? '',
    );
    final descriptionController = TextEditingController(
      text: service?.moTa ?? '',
    );
    final basePriceController = TextEditingController(
      text: service?.giaCoBan.toString() ?? '',
    );
    final pricePerKmController = TextEditingController(
      text: service?.giaMoiKm.toString() ?? '',
    );

    bool active = service?.trangThai ?? true;
    String? validationMessage;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEditing ? 'Chỉnh sửa dịch vụ' : 'Thêm dịch vụ mới'),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isEditing) ...[
                        _buildDialogField(
                          controller: codeController,
                          label: 'Mã dịch vụ',
                          hint: 'Ví dụ: BIKE',
                        ),
                        const SizedBox(height: 14),
                      ],
                      _buildDialogField(
                        controller: nameController,
                        label: 'Tên dịch vụ',
                        hint: 'Nhập tên dịch vụ',
                      ),
                      const SizedBox(height: 14),
                      _buildDialogField(
                        controller: descriptionController,
                        label: 'Mô tả',
                        hint: 'Nhập mô tả dịch vụ',
                        maxLines: 3,
                        required: false,
                      ),
                      const SizedBox(height: 14),
                      _buildDialogField(
                        controller: basePriceController,
                        label: 'Giá cơ bản (VNĐ)',
                        hint: 'Nhập giá cơ bản',
                        number: true,
                      ),
                      const SizedBox(height: 14),
                      _buildDialogField(
                        controller: pricePerKmController,
                        label: 'Giá mỗi km (VNĐ)',
                        hint: 'Nhập giá mỗi km',
                        number: true,
                      ),
                      const SizedBox(height: 14),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Hoạt động'),
                        subtitle: Text(
                          active
                              ? 'Dịch vụ đang được kích hoạt'
                              : 'Dịch vụ đang ngừng hoạt động',
                        ),
                        value: active,
                        onChanged: (value) {
                          setDialogState(() => active = value);
                        },
                      ),
                      if (validationMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          validationMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final code = codeController.text.trim();
                    final basePrice = double.tryParse(
                      basePriceController.text.trim(),
                    );
                    final pricePerKm = double.tryParse(
                      pricePerKmController.text.trim(),
                    );

                    if ((!isEditing && code.isEmpty) ||
                        name.isEmpty ||
                        basePrice == null ||
                        pricePerKm == null ||
                        basePrice < 0 ||
                        pricePerKm < 0) {
                      setDialogState(() {
                        validationMessage = 'Vui lòng nhập đầy đủ thông tin hợp lệ. Giá không được âm.';
                      });
                      return;
                    }

                    final provider = this.context.read<ServiceProvider>();

                    bool success;

                    if (isEditing) {
                      success = await provider.updateService(
                        id: service.loaiDichVuId,
                        tenDichVu: name,
                        moTa: descriptionController.text.trim().isEmpty
                            ? null
                            : descriptionController.text.trim(),
                        giaCoBan: basePrice,
                        giaMoiKm: pricePerKm,
                        trangThai: active,
                      );
                    } else {
                      success = await provider.createService(
                        maDichVu: code,
                        tenDichVu: name,
                        moTa: descriptionController.text.trim().isEmpty
                            ? null
                            : descriptionController.text.trim(),
                        giaCoBan: basePrice,
                        giaMoiKm: pricePerKm,
                        trangThai: active,
                      );
                    }

                    if (!dialogContext.mounted) return;

                    if (success) {
                      Navigator.pop(dialogContext, true);
                    } else {
                      setDialogState(() {
                        validationMessage =
                            provider.errorMessage ?? 'Thao tác thất bại.';
                      });
                    }
                  },
                  child: Text(isEditing ? 'Lưu thay đổi' : 'Thêm dịch vụ'),
                ),
              ],
            );
          },
        );
      },
    );

    codeController.dispose();
    nameController.dispose();
    descriptionController.dispose();
    basePriceController.dispose();
    pricePerKmController.dispose();

    if (result == true && mounted) {
      ScaffoldMessenger.of(this.context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Cập nhật dịch vụ thành công.'
                : 'Thêm dịch vụ thành công.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Widget _buildDialogField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    bool number = false,
    bool required = true,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: required ? label : '$label (không bắt buộc)',
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
    );
  }

  // ================= CONFIRM STATUS =================

  Future<void> _confirmToggleStatus(
    BuildContext context,
    ServiceModel service,
    ServiceProvider provider,
  ) async {
    final newStatus = !service.trangThai;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            newStatus ? 'Kích hoạt dịch vụ' : 'Ngừng hoạt động dịch vụ',
          ),
          content: Text(
            newStatus
                ? 'Bạn có chắc chắn muốn kích hoạt "${service.tenDichVu}"?'
                : 'Bạn có chắc chắn muốn ngừng hoạt động "${service.tenDichVu}"?',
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

    final success = await provider.updateServiceStatus(
      id: service.loaiDichVuId,
      trangThai: newStatus,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(this.context).showSnackBar(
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

  // ================= FORMAT MONEY =================

  String _formatMoney(double value) {
    return '${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')} đ';
  }
}
