import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _formatDate(DateTime? date) {
    if (date == null) return 'Chưa cập nhật';

    final localDate = date.toLocal();

    return '${localDate.day.toString().padLeft(2, '0')}/'
        '${localDate.month.toString().padLeft(2, '0')}/'
        '${localDate.year}';
  }

  String _formatGender(String? gender) {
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

  Widget _infoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primary, size: 23),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Đăng xuất'),
          content: const Text(
            'Bạn có chắc chắn muốn đăng xuất khỏi tài khoản?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Đăng xuất',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    await context.read<AuthProvider>().logout();

    if (!context.mounted) return;

    context.go('/login');
  }

  void _editProfile(BuildContext context) {
    context.push('/profile/edit');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Hồ sơ cá nhân',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          final passenger = auth.passenger;

          if (passenger == null) {
            return const Center(child: Text('Không có thông tin tài khoản.'));
          }

          final displayName = passenger.hoTen?.isNotEmpty == true
              ? passenger.hoTen!
              : passenger.tenDangNhap;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 10),

                CircleAvatar(
                  radius: 48,
                  backgroundColor: AppTheme.primary.withAlpha(25),
                  child: Text(
                    displayName.isNotEmpty ? displayName[0].toUpperCase() : 'P',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  passenger.email ?? 'Chưa cập nhật email',
                  style: const TextStyle(color: AppTheme.textSecondary),
                ),

                const SizedBox(height: 28),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(19),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Thông tin tài khoản',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),
                      const Divider(),

                      _infoItem(
                        icon: Icons.person_outline,
                        label: 'Tên đăng nhập',
                        value: passenger.tenDangNhap,
                      ),

                      _infoItem(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: passenger.email ?? 'Chưa cập nhật',
                      ),

                      _infoItem(
                        icon: Icons.phone_outlined,
                        label: 'Số điện thoại',
                        value: passenger.soDienThoai ?? 'Chưa cập nhật',
                      ),

                      _infoItem(
                        icon: Icons.badge_outlined,
                        label: 'Mã hành khách',
                        value: passenger.khachHangId,
                      ),

                      _infoItem(
                        icon: Icons.cake_outlined,
                        label: 'Ngày sinh',
                        value: _formatDate(passenger.ngaySinh),
                      ),

                      _infoItem(
                        icon: Icons.wc_outlined,
                        label: 'Giới tính',
                        value: _formatGender(passenger.gioiTinh),
                      ),

                      _infoItem(
                        icon: Icons.verified_user_outlined,
                        label: 'Trạng thái tài khoản',
                        value: passenger.trangThai,
                      ),

                      _infoItem(
                        icon: Icons.calendar_today_outlined,
                        label: 'Ngày tạo tài khoản',
                        value: _formatDate(passenger.ngayTaoTaiKhoan),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Nút chỉnh sửa hồ sơ
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: auth.isLoading
                        ? null
                        : () => _editProfile(context),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text(
                      'CHỈNH SỬA HỒ SƠ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Nút đăng xuất
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: auth.isLoading
                        ? null
                        : () => _confirmLogout(context),
                    icon: const Icon(Icons.logout, color: Colors.red),
                    label: const Text(
                      'ĐĂNG XUẤT',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}
