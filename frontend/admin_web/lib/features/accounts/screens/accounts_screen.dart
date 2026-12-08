import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../features/auth/providers/auth_provider.dart';
import '../models/account_model.dart';
import '../providers/account_provider.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AccountProvider>().fetchAccounts();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AccountProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPageHeading(provider),
            const SizedBox(height: 22),
            _buildFilterCard(provider),
            const SizedBox(height: 18),
            _buildAccountTable(provider),
            const SizedBox(height: 16),
            if (provider.pagination != null) _buildPagination(provider),
          ],
        ),
      ),
    );
  }

  Widget _buildPageHeading(AccountProvider provider) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quản lý tài khoản',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Theo dõi và quản lý trạng thái tài khoản trong hệ thống',
                style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: provider.isLoading
              ? null
              : () => provider.fetchAccounts(
                  page: provider.pagination?.page ?? 1,
                ),
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('Làm mới'),
        ),
      ],
    );
  }

  Widget _buildFilterCard(AccountProvider provider) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 850;

          final searchField = TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: provider.search,
            decoration: InputDecoration(
              hintText: 'Tên đăng nhập, email hoặc số điện thoại',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Xóa tìm kiếm',
                onPressed: () {
                  _searchController.clear();
                  provider.search('');
                },
                icon: const Icon(Icons.close),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
            ),
          );

          final roleFilter = DropdownButtonFormField<String>(
            value: provider.selectedRole ?? '',
            decoration: _filterDecoration('Vai trò'),
            items: const [
              DropdownMenuItem(value: '', child: Text('Tất cả vai trò')),
              DropdownMenuItem(value: 'ADMIN', child: Text('Admin')),
              DropdownMenuItem(value: 'PASSENGER', child: Text('Khách hàng')),
              DropdownMenuItem(value: 'DRIVER', child: Text('Tài xế')),
            ],
            onChanged: (value) {
              provider.filterByRole(
                value == null || value.isEmpty ? null : value,
              );
            },
          );

          final statusFilter = DropdownButtonFormField<String>(
            value: provider.selectedStatus ?? '',
            decoration: _filterDecoration('Trạng thái'),
            items: const [
              DropdownMenuItem(value: '', child: Text('Tất cả trạng thái')),
              DropdownMenuItem(value: 'ACTIVE', child: Text('Hoạt động')),
              DropdownMenuItem(value: 'LOCKED', child: Text('Đã khóa')),
              DropdownMenuItem(value: 'PENDING', child: Text('Chờ duyệt')),
            ],
            onChanged: (value) {
              provider.filterByStatus(
                value == null || value.isEmpty ? null : value,
              );
            },
          );

          final searchButton = SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: provider.isLoading
                  ? null
                  : () => provider.search(_searchController.text),
              icon: const Icon(Icons.search, size: 18),
              label: const Text('Tìm kiếm'),
            ),
          );

          if (isNarrow) {
            return Column(
              children: [
                searchField,
                const SizedBox(height: 12),
                roleFilter,
                const SizedBox(height: 12),
                statusFilter,
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, child: searchButton),
              ],
            );
          }

          return Row(
            children: [
              Expanded(flex: 3, child: searchField),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: roleFilter),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: statusFilter),
              const SizedBox(width: 12),
              searchButton,
            ],
          );
        },
      ),
    );
  }

  Widget _buildAccountTable(AccountProvider provider) {
    return Container(
      width: double.infinity,
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Danh sách tài khoản',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
                Text(
                  'Tổng: ${provider.pagination?.total ?? 0} tài khoản',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (provider.isLoading)
            const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (provider.errorMessage != null)
            _buildError(provider)
          else if (provider.accounts.isEmpty)
            const Padding(
              padding: EdgeInsets.all(48),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.person_search_outlined,
                      size: 42,
                      color: Color(0xFF94A3B8),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Không tìm thấy tài khoản nào.',
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            )
          else
            _buildDataTable(provider),
        ],
      ),
    );
  }

  Widget _buildDataTable(AccountProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
              columnSpacing: 25,
              horizontalMargin: 18,
              columns: const [
                DataColumn(label: Text('Tài khoản')),
                DataColumn(label: Text('Email')),
                DataColumn(label: Text('Số điện thoại')),
                DataColumn(label: Text('Vai trò')),
                DataColumn(label: Text('Trạng thái')),
                DataColumn(label: Text('Thao tác')),
              ],
              rows: provider.accounts.map((account) {
                return DataRow(
                  cells: [
                    DataCell(
                      SizedBox(
                        width: 140,
                        child: Text(
                          account.username,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    DataCell(
                      SizedBox(width: 190, child: Text(account.email ?? '—')),
                    ),
                    DataCell(Text(account.phone.isEmpty ? '—' : account.phone)),
                    DataCell(_roleBadge(account.role)),
                    DataCell(_statusBadge(account.status)),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Xem thông tin',
                            onPressed: () => _showAccountDetails(account),
                            icon: const Icon(
                              Icons.visibility_outlined,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                          if (_canChangeStatus(account))
                            IconButton(
                              tooltip: account.status == 'ACTIVE'
                                  ? 'Khóa tài khoản'
                                  : 'Mở khóa tài khoản',
                              onPressed: provider.isUpdating
                                  ? null
                                  : () => _confirmStatusChange(
                                      account,
                                      account.status == 'ACTIVE'
                                          ? 'LOCKED'
                                          : 'ACTIVE',
                                    ),
                              icon: Icon(
                                account.status == 'ACTIVE'
                                    ? Icons.lock_outline
                                    : Icons.lock_open_outlined,
                                color: account.status == 'ACTIVE'
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFF16A34A),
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
        );
      },
    );
  }

  bool _canChangeStatus(AccountModel account) {
    final currentAdminId = context.read<AuthProvider>().admin?.taiKhoanId;

    return account.role != 'ADMIN' &&
        account.id != currentAdminId &&
        (account.status == 'ACTIVE' || account.status == 'LOCKED');
  }

  Widget _buildError(AccountProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 38),
            const SizedBox(height: 10),
            Text(
              provider.errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => provider.fetchAccounts(),
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPagination(AccountProvider provider) {
    final pagination = provider.pagination!;
    final currentPage = pagination.page;
    final totalPages = pagination.totalPages;

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          'Trang $currentPage / ${totalPages == 0 ? 1 : totalPages}',
          style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
        ),
        const SizedBox(width: 14),
        IconButton(
          tooltip: 'Trang trước',
          onPressed: provider.isLoading || currentPage <= 1
              ? null
              : () => provider.fetchAccounts(page: currentPage - 1),
          icon: const Icon(Icons.chevron_left),
        ),
        IconButton(
          tooltip: 'Trang sau',
          onPressed: provider.isLoading || currentPage >= totalPages
              ? null
              : () => provider.fetchAccounts(page: currentPage + 1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _roleBadge(String role) {
    final labels = {
      'ADMIN': 'Quản trị viên',
      'PASSENGER': 'Khách hàng',
      'DRIVER': 'Tài xế',
    };

    return _badge(labels[role] ?? role, const Color(0xFF2563EB));
  }

  Widget _statusBadge(String status) {
    switch (status) {
      case 'ACTIVE':
        return _badge('Hoạt động', const Color(0xFF16A34A));
      case 'LOCKED':
        return _badge('Đã khóa', const Color(0xFFDC2626));
      case 'PENDING':
        return _badge('Chờ duyệt', const Color(0xFFD97706));
      default:
        return _badge(status, const Color(0xFF64748B));
    }
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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

  Future<void> _confirmStatusChange(
    AccountModel account,
    String newStatus,
  ) async {
    final isLocking = newStatus == 'LOCKED';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(
            isLocking ? Icons.lock_outline : Icons.lock_open_outlined,
            color: isLocking
                ? const Color(0xFFDC2626)
                : const Color(0xFF16A34A),
            size: 34,
          ),
          title: Text(
            isLocking ? 'Xác nhận khóa tài khoản' : 'Xác nhận mở khóa',
          ),
          content: Text(
            isLocking
                ? 'Bạn có chắc chắn muốn khóa tài khoản "${account.username}" không?'
                : 'Bạn có chắc chắn muốn mở khóa tài khoản "${account.username}" không?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: isLocking
                    ? const Color(0xFFDC2626)
                    : const Color(0xFF16A34A),
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(isLocking ? 'Khóa tài khoản' : 'Mở khóa'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final success = await context.read<AccountProvider>().changeStatus(
      account: account,
      newStatus: newStatus,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (isLocking
                    ? 'Đã khóa tài khoản ${account.username}.'
                    : 'Đã mở khóa tài khoản ${account.username}.')
              : context.read<AccountProvider>().errorMessage ??
                    'Không thể cập nhật tài khoản.',
        ),
        backgroundColor: success
            ? const Color(0xFF16A34A)
            : const Color(0xFFDC2626),
      ),
    );
  }

  void _showAccountDetails(AccountModel account) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Thông tin tài khoản'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _detailRow('Mã tài khoản', account.id),
                _detailRow('Tên đăng nhập', account.username),
                _detailRow('Email', account.email ?? 'Chưa cập nhật'),
                _detailRow('Số điện thoại', account.phone),
                _detailRow('Vai trò', _roleLabel(account.role)),
                _detailRow('Trạng thái', _statusLabel(account.status)),
                _detailRow(
                  'Ngày tạo',
                  account.createdAt == null
                      ? '—'
                      : _formatDate(account.createdAt!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Đóng'),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'ADMIN':
        return 'Quản trị viên';
      case 'PASSENGER':
        return 'Khách hàng';
      case 'DRIVER':
        return 'Tài xế';
      default:
        return role;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'ACTIVE':
        return 'Hoạt động';
      case 'LOCKED':
        return 'Đã khóa';
      case 'PENDING':
        return 'Chờ duyệt';
      default:
        return status;
    }
  }

  String _formatDate(DateTime date) {
    final value = date.toLocal();

    String two(int number) => number.toString().padLeft(2, '0');

    return '${two(value.day)}/${two(value.month)}/${value.year} '
        '${two(value.hour)}:${two(value.minute)}';
  }

  InputDecoration _filterDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE8EDF3)),
    );
  }
}
