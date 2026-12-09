import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/customer_model.dart';
import '../providers/customer_provider.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _statusFilter = 'ALL';

  static const Color primaryColor = Color(0xFF1565C0);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CustomerProvider>().fetchCustomers(page: 1);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Chuẩn hóa tiếng Việt để tìm kiếm không dấu.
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

    groups.forEach((base, chars) {
      for (final character in chars.split('')) {
        result = result.replaceAll(character, base);
      }
    });

    return result;
  }

  List<CustomerModel> _filterCustomers(List<CustomerModel> customers) {
    final query = _normalizeSearchText(_searchQuery);
    final keywords = query.isEmpty ? <String>[] : query.split(RegExp(r'\s+'));

    return customers.where((customer) {
      final matchesStatus =
          _statusFilter == 'ALL' ||
          customer.trangThai.toUpperCase() == _statusFilter;

      if (!matchesStatus) return false;
      if (keywords.isEmpty) return true;

      final searchableText = _normalizeSearchText(
        [
          customer.hoTen,
          customer.tenDangNhap,
          customer.email ?? '',
          customer.soDienThoai,
        ].join(' '),
      );

      return keywords.every((keyword) => searchableText.contains(keyword));
    }).toList();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '—';

    final localDate = date.toLocal();
    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final year = localDate.year;

    return '$day/$month/$year';
  }

  String _statusLabel(String status) {
    switch (status.toUpperCase()) {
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

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return const Color(0xFF16A34A);
      case 'LOCKED':
        return const Color(0xFFDC2626);
      case 'PENDING':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF64748B);
    }
  }

  Widget _buildStatusChip(String status) {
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

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE8EDF3)),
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
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(CustomerProvider provider) {
    final total = provider.pagination?.total ?? 0;

    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quản lý khách hàng',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Theo dõi và quản lý thông tin tài khoản khách hàng.',
                style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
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

  Widget _buildSummary(CustomerProvider provider) {
    final customers = provider.customers;

    final activeCount = customers
        .where((customer) => customer.trangThai.toUpperCase() == 'ACTIVE')
        .length;

    final lockedCount = customers
        .where((customer) => customer.trangThai.toUpperCase() == 'LOCKED')
        .length;

    return Row(
      children: [
        _buildSummaryCard(
          title: 'Tổng khách hàng',
          value: '${provider.pagination?.total ?? 0}',
          icon: Icons.people_outline,
          color: const Color(0xFF2563EB),
        ),
        const SizedBox(width: 14),
        _buildSummaryCard(
          title: 'Đang hoạt động (trang này)',
          value: '$activeCount',
          icon: Icons.check_circle_outline,
          color: const Color(0xFF16A34A),
        ),
        const SizedBox(width: 14),
        _buildSummaryCard(
          title: 'Đã khóa (trang này)',
          value: '$lockedCount',
          icon: Icons.lock_outline,
          color: const Color(0xFFDC2626),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Tìm theo tên, username, email, số điện thoại...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                      icon: const Icon(Icons.close),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        const SizedBox(width: 14),
        SizedBox(
          width: 190,
          child: DropdownButtonFormField<String>(
            initialValue: _statusFilter,
            decoration: InputDecoration(
              labelText: 'Trạng thái',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
            ),
            items: const [
              DropdownMenuItem(value: 'ALL', child: Text('Tất cả')),
              DropdownMenuItem(value: 'ACTIVE', child: Text('Hoạt động')),
              DropdownMenuItem(value: 'LOCKED', child: Text('Đã khóa')),
              DropdownMenuItem(value: 'PENDING', child: Text('Chờ xử lý')),
            ],
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _statusFilter = value;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerTable(List<CustomerModel> customers) {
    if (customers.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.person_search_outlined,
                size: 48,
                color: Color(0xFF94A3B8),
              ),
              SizedBox(height: 12),
              Text(
                'Không tìm thấy khách hàng phù hợp.',
                style: TextStyle(color: Color(0xFF64748B)),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        showCheckboxColumn: false,
        headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
        columnSpacing: 28,
        horizontalMargin: 20,
        columns: const [
          DataColumn(label: Text('Khách hàng')),
          DataColumn(label: Text('Tên đăng nhập')),
          DataColumn(label: Text('Email')),
          DataColumn(label: Text('Số điện thoại')),
          DataColumn(label: Text('Ngày sinh')),
          DataColumn(label: Text('Trạng thái')),
          DataColumn(label: Text('Ngày tạo')),
          DataColumn(label: Text('Thao tác')),
        ],
        rows: customers.map((customer) {
          return DataRow(
            onSelectChanged: (_) {
              context.go('/customers/${customer.khachHangId}');
            },
            cells: [
              DataCell(
                Row(
                  children: [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: const Color(0xFFEAF2FF),
                      backgroundImage:
                          customer.anhDaiDien != null &&
                              customer.anhDaiDien!.isNotEmpty
                          ? NetworkImage(customer.anhDaiDien!)
                          : null,
                      child:
                          customer.anhDaiDien == null ||
                              customer.anhDaiDien!.isEmpty
                          ? const Icon(
                              Icons.person_outline,
                              size: 19,
                              color: primaryColor,
                            )
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      customer.hoTen,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(Text(customer.tenDangNhap)),
              DataCell(Text(customer.email ?? '—')),
              DataCell(Text(customer.soDienThoai)),
              DataCell(Text(_formatDate(customer.ngaySinh))),
              DataCell(_buildStatusChip(customer.trangThai)),
              DataCell(Text(_formatDate(customer.ngayTaoTaiKhoan))),
              DataCell(
                IconButton(
                  tooltip: 'Xem chi tiết',
                  onPressed: () {
                    context.go('/customers/${customer.khachHangId}');
                  },
                  icon: const Icon(
                    Icons.visibility_outlined,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPagination(CustomerProvider provider) {
    final pagination = provider.pagination;

    if (pagination == null) return const SizedBox.shrink();

    final totalPages = pagination.totalPages;
    final currentPage = provider.currentPage;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Tổng ${pagination.total} khách hàng • '
              'Trang $currentPage/$totalPages',
              style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
          ),
          IconButton(
            tooltip: 'Trang trước',
            onPressed: currentPage > 1 && !provider.isLoading
                ? () => provider.goToPage(currentPage - 1)
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$currentPage',
              style: const TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Trang tiếp theo',
            onPressed: currentPage < totalPages && !provider.isLoading
                ? () => provider.goToPage(currentPage + 1)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget _buildError(CustomerProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFDC2626), size: 48),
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CustomerProvider>(
      builder: (context, provider, child) {
        final filteredCustomers = _filterCustomers(provider.customers);

        return Container(
          color: const Color(0xFFF5F7FB),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(provider),
                const SizedBox(height: 22),
                _buildSummary(provider),
                const SizedBox(height: 22),
                _buildFilters(),
                const SizedBox(height: 18),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE8EDF3)),
                    ),
                    child: provider.isLoading && provider.customers.isEmpty
                        ? const Center(child: CircularProgressIndicator())
                        : provider.errorMessage != null &&
                              provider.customers.isEmpty
                        ? _buildError(provider)
                        : Column(
                            children: [
                              if (provider.isLoading)
                                const LinearProgressIndicator(minHeight: 2),
                              Expanded(
                                child: SingleChildScrollView(
                                  child: _buildCustomerTable(filteredCustomers),
                                ),
                              ),
                              const Divider(
                                height: 1,
                                color: Color(0xFFE8EDF3),
                              ),
                              _buildPagination(provider),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
