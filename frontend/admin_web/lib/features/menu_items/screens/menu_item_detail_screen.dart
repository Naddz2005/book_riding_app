import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../food_categories/models/food_category_model.dart';
import '../../food_categories/services/food_category_service.dart';

import '../models/menu_item_model.dart';
import '../providers/menu_item_provider.dart';

class MenuItemDetailScreen extends StatefulWidget {
  final String id;

  const MenuItemDetailScreen({super.key, required this.id});

  @override
  State<MenuItemDetailScreen> createState() => _MenuItemDetailScreenState();
}

class _MenuItemDetailScreenState extends State<MenuItemDetailScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageController = TextEditingController();

  final FoodCategoryService _categoryService = FoodCategoryService();

  List<FoodCategoryModel> _categories = [];

  int? _selectedCategoryId;

  bool _isLoadingCategories = false;
  bool _isEditing = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  // ==========================================
  // TẢI DỮ LIỆU
  // ==========================================

  Future<void> _loadData() async {
    final provider = context.read<MenuItemProvider>();

    provider.clearSelectedMenuItem();

    await Future.wait([
      provider.fetchMenuItemDetail(widget.id),
      _loadCategories(),
    ]);

    if (!mounted) return;

    final item = provider.selectedMenuItem;

    if (item != null) {
      _initializeForm(item);
    }
  }

  // ==========================================
  // TẢI DANH SÁCH DANH MỤC
  // ==========================================

  Future<void> _loadCategories() async {
    setState(() {
      _isLoadingCategories = true;
    });

    try {
      final result = await _categoryService.getCategories(page: 1, limit: 100);

      if (!mounted) return;

      setState(() {
        _categories = result['categories'] as List<FoodCategoryModel>? ?? [];
      });
    } catch (e) {
      if (!mounted) return;

      _showMessage('Không thể tải danh sách danh mục: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingCategories = false;
        });
      }
    }
  }

  // ==========================================
  // ĐIỀN DỮ LIỆU VÀO FORM
  // ==========================================

  void _initializeForm(MenuItemModel item) {
    _nameController.text = item.tenMonAn;
    _descriptionController.text = item.moTa ?? '';
    _priceController.text = item.gia.toStringAsFixed(0);
    _imageController.text = item.hinhAnh ?? '';

    _selectedCategoryId = item.danhMucMonAnId;
    _isInitialized = true;

    setState(() {});
  }

  // ==========================================
  // HIỂN THỊ THÔNG BÁO
  // ==========================================

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // ==========================================
  // ĐỊNH DẠNG TIỀN
  // ==========================================

  String _formatPrice(double price) {
    final value = price.toStringAsFixed(0);
    final buffer = StringBuffer();

    for (int i = 0; i < value.length; i++) {
      buffer.write(value[i]);

      final remaining = value.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }

    return '${buffer.toString()} đ';
  }

  // ==========================================
  // LƯU THAY ĐỔI
  // ==========================================

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedCategoryId == null) {
      _showMessage('Vui lòng chọn danh mục món ăn.', isError: true);
      return;
    }

    final price = double.tryParse(
      _priceController.text.trim().replaceAll(',', '.'),
    );

    if (price == null || price < 0) {
      _showMessage('Giá món ăn không hợp lệ.', isError: true);
      return;
    }

    final provider = context.read<MenuItemProvider>();

    final success = await provider.updateMenuItem(
      id: widget.id,
      categoryId: _selectedCategoryId!,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      price: price,
      image: _imageController.text.trim().isEmpty
          ? null
          : _imageController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      setState(() {
        _isEditing = false;
      });

      _showMessage(provider.successMessage ?? 'Cập nhật món ăn thành công!');
    } else {
      _showMessage(
        provider.errorMessage ?? 'Cập nhật món ăn thất bại.',
        isError: true,
      );
    }
  }

  // ==========================================
  // BẬT / TẮT KINH DOANH
  // ==========================================

  Future<void> _toggleStatus(MenuItemModel item, bool value) async {
    final provider = context.read<MenuItemProvider>();

    final success = await provider.updateMenuItemStatus(
      id: widget.id,
      status: value,
    );

    if (!mounted) return;

    if (success) {
      _showMessage(
        value ? 'Đã bật kinh doanh món ăn.' : 'Đã ngừng kinh doanh món ăn.',
      );
    } else {
      _showMessage(
        provider.errorMessage ?? 'Không thể cập nhật trạng thái.',
        isError: true,
      );
    }
  }

  // ==========================================
  // XÓA MÓN ĂN
  // ==========================================

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xác nhận xóa món ăn'),
          content: const Text(
            'Bạn có chắc chắn muốn xóa món ăn này không?\n\n'
            'Thao tác này không thể hoàn tác. '
            'Món ăn đã được sử dụng trong đơn hàng có thể '
            'không được phép xóa.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Xóa món ăn'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    final provider = context.read<MenuItemProvider>();

    final success = await provider.deleteMenuItem(widget.id);

    if (!mounted) return;

    if (success) {
      _showMessage('Xóa món ăn thành công!');

      context.go('/menu-items');
    } else {
      _showMessage(
        provider.errorMessage ?? 'Không thể xóa món ăn.',
        isError: true,
      );
    }
  }

  // ==========================================
  // QUAY LẠI DANH SÁCH
  // ==========================================

  void _goBack() {
    context.go('/menu-items');
  }

  // ==========================================
  // Ô NHẬP LIỆU
  // ==========================================

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: _isEditing,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        filled: !_isEditing,
        fillColor: _isEditing ? Colors.white : Colors.grey.shade50,
      ),
    );
  }

  // ==========================================
  // THÔNG TIN CHUNG
  // ==========================================

  Widget _buildInformationSection(MenuItemModel item) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Thông tin món ăn',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 22),

            _buildTextField(
              label: 'Tên món ăn *',
              controller: _nameController,
              hint: 'Nhập tên món ăn',
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập tên món ăn';
                }

                if (value.trim().length > 150) {
                  return 'Tên món ăn không được vượt quá 150 ký tự';
                }

                return null;
              },
            ),

            const SizedBox(height: 18),

            DropdownButtonFormField<int>(
              value: _selectedCategoryId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Danh mục món ăn *',
                border: const OutlineInputBorder(),
                filled: !_isEditing,
                fillColor: _isEditing ? Colors.white : Colors.grey.shade50,
              ),
              items: _categories.map((category) {
                return DropdownMenuItem<int>(
                  value: category.danhMucMonAnId,
                  child: Text(
                    '${category.tenDanhMuc} - ${category.tenNhaHang ?? 'Nhà hàng #${category.nhaHangId}'}',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: _isEditing && !_isLoadingCategories
                  ? (value) {
                      setState(() {
                        _selectedCategoryId = value;
                      });
                    }
                  : null,
              validator: (value) {
                if (value == null) {
                  return 'Vui lòng chọn danh mục';
                }

                return null;
              },
            ),

            const SizedBox(height: 18),

            _buildTextField(
              label: 'Mô tả món ăn',
              controller: _descriptionController,
              hint: 'Nhập mô tả món ăn',
              maxLines: 4,
            ),

            const SizedBox(height: 18),

            _buildTextField(
              label: 'Giá bán (VNĐ) *',
              controller: _priceController,
              hint: 'Ví dụ: 45000',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập giá bán';
                }

                final price = double.tryParse(
                  value.trim().replaceAll(',', '.'),
                );

                if (price == null || price < 0) {
                  return 'Giá bán không hợp lệ';
                }

                return null;
              },
            ),

            const SizedBox(height: 18),

            _buildTextField(
              label: 'Đường dẫn hình ảnh',
              controller: _imageController,
              hint: 'https://example.com/image.jpg',
            ),

            const SizedBox(height: 12),

            if (_imageController.text.trim().isNotEmpty) _buildImagePreview(),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // XEM TRƯỚC HÌNH ẢNH
  // ==========================================

  Widget _buildImagePreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Hình ảnh hiện tại',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            _imageController.text.trim(),
            height: 180,
            width: 240,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 240,
                height: 120,
                color: Colors.grey.shade100,
                alignment: Alignment.center,
                child: const Text(
                  'Không thể tải hình ảnh',
                  style: TextStyle(color: Colors.grey),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ==========================================
  // THÔNG TIN NHÀ HÀNG
  // ==========================================

  Widget _buildRestaurantSection(MenuItemModel item) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin nhà hàng',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 18),

          _buildInfoRow(
            icon: Icons.store_outlined,
            label: 'Nhà hàng',
            value: item.tenNhaHang ?? 'Không xác định',
          ),

          const Divider(height: 24),

          _buildInfoRow(
            icon: Icons.category_outlined,
            label: 'Danh mục',
            value: item.tenDanhMuc ?? 'Không xác định',
          ),

          const Divider(height: 24),

          _buildInfoRow(
            icon: Icons.tag,
            label: 'Mã món ăn',
            value: '#${item.monAnId}',
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DÒNG THÔNG TIN
  // ==========================================

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF1565C0), size: 21),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: TextStyle(color: Colors.grey.shade600)),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TRẠNG THÁI KINH DOANH
  // ==========================================

  Widget _buildStatusSection(MenuItemProvider provider, MenuItemModel item) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text(
          'Trạng thái kinh doanh',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          item.trangThaiHienThi,
          style: TextStyle(
            color: item.dangKinhDoanh ? Colors.green : Colors.red,
          ),
        ),
        value: item.dangKinhDoanh,
        activeThumbColor: Colors.green,
        onChanged: provider.isUpdatingStatus
            ? null
            : (value) => _toggleStatus(item, value),
      ),
    );
  }

  // ==========================================
  // NÚT THAO TÁC
  // ==========================================

  Widget _buildActionButtons(MenuItemProvider provider) {
    if (_isEditing) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          OutlinedButton.icon(
            onPressed: provider.isSubmitting
                ? null
                : () {
                    final item = provider.selectedMenuItem;

                    if (item != null) {
                      _initializeForm(item);
                    }

                    setState(() {
                      _isEditing = false;
                    });
                  },
            icon: const Icon(Icons.close),
            label: const Text('Hủy'),
          ),

          const SizedBox(width: 12),

          ElevatedButton.icon(
            onPressed: provider.isSubmitting ? null : _saveChanges,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            ),
            icon: provider.isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(provider.isSubmitting ? 'Đang lưu...' : 'Lưu thay đổi'),
          ),
        ],
      );
    }

    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 12,
      runSpacing: 10,
      children: [
        OutlinedButton.icon(
          onPressed: provider.isDeleting ? null : _confirmDelete,
          style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Xóa món ăn'),
        ),

        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              _isEditing = true;
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1565C0),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Chỉnh sửa'),
        ),
      ],
    );
  }

  // ==========================================
  // GIAO DIỆN CHÍNH
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Consumer<MenuItemProvider>(
      builder: (context, provider, child) {
        final item = provider.selectedMenuItem;

        if (provider.isDetailLoading) {
          return const Scaffold(
            backgroundColor: Color(0xFFF5F7FA),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (item == null) {
          return Scaffold(
            backgroundColor: const Color(0xFFF5F7FA),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 50),
                  const SizedBox(height: 12),
                  Text(
                    provider.errorMessage ?? 'Không tìm thấy thông tin món ăn.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _loadData,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Thử lại'),
                  ),
                  TextButton(
                    onPressed: _goBack,
                    child: const Text('Quay lại danh sách'),
                  ),
                ],
              ),
            ),
          );
        }

        if (!_isInitialized) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !_isInitialized) {
              _initializeForm(item);
            }
          });
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TIÊU ĐỀ
                  Row(
                    children: [
                      IconButton(
                        onPressed: _goBack,
                        icon: const Icon(Icons.arrow_back),
                        tooltip: 'Quay lại',
                      ),

                      const SizedBox(width: 8),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Chi tiết món ăn',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Xem và quản lý thông tin món ăn',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),

                      IconButton(
                        tooltip: 'Làm mới',
                        onPressed: _loadData,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // TÊN MÓN VÀ GIÁ
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1565C0)
                                .withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.restaurant_menu,
                            size: 30,
                            color: Color(0xFF1565C0),
                          ),
                        ),

                        const SizedBox(width: 16),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.tenMonAn,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Mã món ăn: #${item.monAnId}',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Text(
                          _formatPrice(item.gia),
                          style: const TextStyle(
                            color: Color(0xFF1565C0),
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // THÔNG TIN VÀ NHÀ HÀNG
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 900) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: _buildInformationSection(item),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              flex: 2,
                              child: Column(
                                children: [
                                  _buildRestaurantSection(item),
                                  const SizedBox(height: 20),
                                  _buildStatusSection(provider, item),
                                ],
                              ),
                            ),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          _buildInformationSection(item),
                          const SizedBox(height: 20),
                          _buildRestaurantSection(item),
                          const SizedBox(height: 20),
                          _buildStatusSection(provider, item),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // NÚT THAO TÁC
                  _buildActionButtons(provider),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
