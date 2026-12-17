import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/passenger_model.dart';
import '../../providers/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _hoTenController = TextEditingController();
  final _emailController = TextEditingController();
  final _soDienThoaiController = TextEditingController();

  DateTime? _ngaySinh;
  String? _gioiTinh;

  @override
  void initState() {
    super.initState();

    final passenger = context.read<AuthProvider>().passenger;

    if (passenger != null) {
      _hoTenController.text = passenger.hoTen ?? '';
      _emailController.text = passenger.email ?? '';
      _soDienThoaiController.text = passenger.soDienThoai ?? '';

      // Chuyển ngày từ UTC sang giờ địa phương trước khi hiển thị.
      _ngaySinh = passenger.ngaySinh?.toLocal();

      if (['NAM', 'NU', 'KHAC'].contains(passenger.gioiTinh)) {
        _gioiTinh = passenger.gioiTinh;
      }
    }
  }

  @override
  void dispose() {
    _hoTenController.dispose();
    _emailController.dispose();
    _soDienThoaiController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Chưa chọn ngày sinh';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  String _dateToApiFormat(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _ngaySinh ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Chọn ngày sinh',
      cancelText: 'Hủy',
      confirmText: 'Xác nhận',
    );

    if (selectedDate != null && mounted) {
      setState(() {
        _ngaySinh = selectedDate;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final PassengerModel? passenger = authProvider.passenger;

    if (passenger == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không tìm thấy thông tin hành khách.')),
      );
      return;
    }

    final success = await authProvider.updateProfile(
      hoTen: _hoTenController.text.trim(),
      email: _emailController.text.trim(),
      soDienThoai: _soDienThoaiController.text.trim(),
      ngaySinh: _ngaySinh == null ? '' : _dateToApiFormat(_ngaySinh!),
      gioiTinh: _gioiTinh ?? '',
      anhDaiDien: passenger.anhDaiDien,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cập nhật hồ sơ thành công.'),
          backgroundColor: Colors.green,
        ),
      );

      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.errorMessage ?? 'Không thể cập nhật hồ sơ.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final passenger = auth.passenger;

    return Scaffold(
      appBar: AppBar(title: const Text('Chỉnh sửa hồ sơ'), centerTitle: true),
      body: passenger == null
          ? const Center(child: Text('Không tìm thấy thông tin hành khách.'))
          : AbsorbPointer(
              absorbing: auth.isLoading,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: CircleAvatar(
                          radius: 42,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primaryContainer,
                          child: Text(
                            (passenger.hoTen?.isNotEmpty ?? false)
                                ? passenger.hoTen![0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Center(
                        child: Text(
                          'Thông tin cá nhân',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      _buildTextField(
                        label: 'Họ và tên',
                        controller: _hoTenController,
                        icon: Icons.person_outline,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Vui lòng nhập họ và tên.';
                          }

                          if (value.trim().length > 100) {
                            return 'Họ tên không được vượt quá 100 ký tự.';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      _buildTextField(
                        label: 'Email',
                        controller: _emailController,
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return null;
                          }

                          final email = value.trim();

                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(email)) {
                            return 'Email không hợp lệ.';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      _buildTextField(
                        label: 'Số điện thoại',
                        controller: _soDienThoaiController,
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Vui lòng nhập số điện thoại.';
                          }

                          if (!RegExp(r'^\+?[0-9]{8,15}$')
                              .hasMatch(value.trim())) {
                            return 'Số điện thoại phải có 8–15 chữ số.';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'Ngày sinh',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),

                      const SizedBox(height: 8),

                      InkWell(
                        onTap: _selectDate,
                        borderRadius: BorderRadius.circular(12),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.calendar_month_outlined,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(_formatDate(_ngaySinh)),
                        ),
                      ),

                      const SizedBox(height: 18),

                      DropdownButtonFormField<String>(
                        initialValue: _gioiTinh,
                        decoration: InputDecoration(
                          labelText: 'Giới tính',
                          prefixIcon: const Icon(Icons.wc_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'NAM', child: Text('Nam')),
                          DropdownMenuItem(value: 'NU', child: Text('Nữ')),
                          DropdownMenuItem(value: 'KHAC', child: Text('Khác')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _gioiTinh = value;
                          });
                        },
                      ),

                      const SizedBox(height: 18),

                      TextFormField(
                        initialValue: passenger.tenDangNhap,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Tên đăng nhập',
                          prefixIcon: const Icon(Icons.account_circle_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: auth.isLoading ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: auth.isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Lưu thay đổi',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
