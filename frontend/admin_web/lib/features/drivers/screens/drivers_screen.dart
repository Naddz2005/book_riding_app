import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/driver_model.dart';
import '../providers/driver_provider.dart';

class DriversScreen extends StatefulWidget {
  const DriversScreen({super.key});

  @override
  State<DriversScreen> createState() => _DriversScreenState();
}

class _DriversScreenState extends State<DriversScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DriverProvider>().fetchDrivers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _normalizeSearchText(String text) {
    var result = text.toLowerCase().trim();

    const groups = {
      'a': 'áàảãạăắằẳẵặâấầẩẫậ',
      'e': 'éèẻẽẹêếềểễệ',
      'i': 'íìỉĩị',
      'o': 'óòỏõọôốồổỗộơớờởỡợ',
      'u': 'úùủũụưứừửữự',
      'y': 'ýỳỷỹỵ',
      'd': 'đ',
    };

    groups.forEach((base, accentedCharacters) {
      for (final character in accentedCharacters.split('')) {
        result = result.replaceAll(character, base);
      }
    });

    return result;
  }

  List<DriverModel> _filterDrivers(List<DriverModel> drivers) {
    final query = _normalizeSearchText(_searchQuery);

    if (query.isEmpty) return drivers;

    final keywords = query.split(RegExp(r'\s+'));

    return drivers.where((driver) {
      final searchableText = _normalizeSearchText(
        [
          driver.hoTen,
          driver.tenDangNhap,
          driver.soDienThoai,
          driver.email ?? '',
          driver.soGiayPhepLaiXe,
        ].join(' '),
      );

      return keywords.every((keyword) => searchableText.contains(keyword));
    }).toList();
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
      case 'ACTIVE':
        return 'Hoạt động';
      case 'LOCKED':
        return 'Đã khóa';
      default:
        return status;
    }
  }

  Widget _statusChip(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '—';

    final local = date.toLocal();

    String twoDigits(int value) => value.toString().padLeft(2, '0');

    return '${twoDigits(local.day)}/${twoDigits(local.month)}/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DriverProvider>();
    final drivers = _filterDrivers(provider.drivers);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quản lý tài xế',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Theo dõi hồ sơ và trạng thái hoạt động của tài xế',
                        style: TextStyle(color: Colors.blueGrey),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: provider.isLoading
                      ? null
                      : () => provider.refresh(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Làm mới'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Thanh tìm kiếm
            Card(
              color: Colors.white,
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Tìm theo họ tên, username, email, số điện thoại hoặc GPLX...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(Icons.close),
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Bảng danh sách
            Expanded(
              child: Card(
                color: Colors.white,
                elevation: 0,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Danh sách tài xế',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            'Tổng: ${provider.pagination?.total ?? 0} tài xế',
                            style: const TextStyle(color: Colors.blueGrey),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),

                    if (provider.isLoading)
                      const Expanded(
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (provider.errorMessage != null)
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.red,
                                size: 40,
                              ),
                              const SizedBox(height: 12),
                              Text(provider.errorMessage!),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                onPressed: () => provider.refresh(),
                                icon: const Icon(Icons.refresh),
                                label: const Text('Thử lại'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (drivers.isEmpty)
                      const Expanded(
                        child: Center(child: Text('Không tìm thấy tài xế.')),
                      )
                    else
                      Expanded(
                        child: SingleChildScrollView(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              showCheckboxColumn: false,
                              headingRowColor: WidgetStateProperty.all(
                                const Color(0xFFF8FAFC),
                              ),
                              columns: const [
                                DataColumn(label: Text('Tài xế')),
                                DataColumn(label: Text('Tài khoản')),
                                DataColumn(label: Text('Số điện thoại')),
                                DataColumn(label: Text('GPLX')),
                                DataColumn(label: Text('Hồ sơ')),
                                DataColumn(label: Text('Tài khoản')),
                                DataColumn(label: Text('Hoạt động')),
                                DataColumn(label: Text('Đánh giá')),
                                DataColumn(label: Text('Ngày tạo')),
                              ],
                              rows: drivers.map((driver) {
                                return DataRow(
                                  onSelectChanged: (selected) {
                                    if (selected == true) {
                                      context.go('/drivers/${driver.taiXeId}');
                                    }
                                  },
                                  cells: [
                                    DataCell(
                                      SizedBox(
                                        width: 150,
                                        child: Text(
                                          driver.hoTen,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      SizedBox(
                                        width: 150,
                                        child: Text(driver.tenDangNhap),
                                      ),
                                    ),
                                    DataCell(Text(driver.soDienThoai)),
                                    DataCell(Text(driver.soGiayPhepLaiXe)),
                                    DataCell(_statusChip(driver.trangThaiHoSo)),
                                    DataCell(
                                      _statusChip(driver.trangThaiTaiKhoan),
                                    ),
                                    DataCell(
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.circle,
                                            size: 9,
                                            color: driver.dangOnline
                                                ? Colors.green
                                                : Colors.grey,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            driver.dangOnline
                                                ? 'Trực tuyến'
                                                : 'Ngoại tuyến',
                                          ),
                                        ],
                                      ),
                                    ),
                                    DataCell(
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.star,
                                            color: Colors.amber,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            driver.diemDanhGia.toStringAsFixed(
                                              2,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    DataCell(Text(_formatDate(driver.ngayTao))),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),

                    if (!provider.isLoading &&
                        provider.errorMessage == null &&
                        provider.pagination != null)
                      _buildPagination(provider),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPagination(DriverProvider provider) {
    final pagination = provider.pagination!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'Trang ${pagination.page}/${pagination.totalPages}',
            style: const TextStyle(color: Colors.blueGrey),
          ),
          const SizedBox(width: 16),
          IconButton(
            tooltip: 'Trang trước',
            onPressed: pagination.page > 1
                ? () => provider.goToPage(pagination.page - 1)
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            tooltip: 'Trang sau',
            onPressed: pagination.page < pagination.totalPages
                ? () => provider.goToPage(pagination.page + 1)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
