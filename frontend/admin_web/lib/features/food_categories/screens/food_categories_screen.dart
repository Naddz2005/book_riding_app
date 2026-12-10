import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../models/food_category_model.dart';
import '../providers/food_category_provider.dart';

import '../../restaurants/models/restaurant_model.dart';
import '../../restaurants/services/restaurant_service.dart';

class FoodCategoriesScreen extends StatefulWidget {
  const FoodCategoriesScreen({super.key});

  @override
  State<FoodCategoriesScreen> createState() => _FoodCategoriesScreenState();
}

class _FoodCategoriesScreenState extends State<FoodCategoriesScreen> {
  final TextEditingController _searchController = TextEditingController();

  final RestaurantService _restaurantService = RestaurantService();

  List<RestaurantModel> _restaurants = [];

  bool _isLoadingRestaurants = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FoodCategoryProvider>().fetchCategories();
      _loadRestaurants();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ==========================================
  // TẢI DANH SÁCH NHÀ HÀNG
  // ==========================================

  Future<void> _loadRestaurants() async {
    setState(() {
      _isLoadingRestaurants = true;
    });

    try {
      final result = await _restaurantService.getRestaurants(
        page: 1,
        limit: 100,
      );

      if (!mounted) return;

      setState(() {
        _restaurants = result['restaurants'] as List<RestaurantModel>;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể tải danh sách nhà hàng: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingRestaurants = false;
        });
      }
    }
  }

  // ==========================================
  // HIỂN THỊ THÔNG BÁO
  // ==========================================

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  // ==========================================
  // TẠO / CHỈNH SỬA DANH MỤC
  // ==========================================

  Future<void> _showCategoryDialog({FoodCategoryModel? category}) async {
    final isEditing = category != null;

    final nameController = TextEditingController(
      text: category?.tenDanhMuc ?? '',
    );

    final descriptionController = TextEditingController(
      text: category?.moTa ?? '',
    );

    int? selectedRestaurantId = category?.nhaHangId;

    final openRestaurants = _restaurants
        .where((restaurant) => restaurant.trangThai == 'OPEN')
        .toList();

    if (!isEditing && openRestaurants.isEmpty) {
      _showMessage('Không có nhà hàng đang mở để tạo danh mục.', isError: true);
      return;
    }

    if (isEditing) {
      selectedRestaurantId = category.nhaHangId;
    } else if (openRestaurants.isNotEmpty) {
      selectedRestaurantId = openRestaurants.first.nhaHangId;
    }

    final provider = context.read<FoodCategoryProvider>();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                isEditing ? 'Cập nhật danh mục món ăn' : 'Thêm danh mục món ăn',
              ),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isEditing) ...[
                        const Text(
                          'Nhà hàng',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          value: selectedRestaurantId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'Chọn nhà hàng',
                          ),
                          items: openRestaurants.map((restaurant) {
                            return DropdownMenuItem<int>(
                              value: restaurant.nhaHangId,
                              child: Text(
                                restaurant.tenNhaHang,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setDialogState(() {
                              selectedRestaurantId = value;
                            });
                          },
                        ),
                        const SizedBox(height: 18),
                      ] else ...[
                        const Text(
                          'Nhà hàng',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          category.tenNhaHang ??
                              'Nhà hàng #${category.nhaHangId}',
                        ),
                        const SizedBox(height: 18),
                      ],
                      const Text(
                        'Tên danh mục',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: nameController,
                        maxLength: 100,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Nhập tên danh mục',
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Mô tả',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Nhập mô tả danh mục',
                          alignLabelWithHint: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: provider.isSubmitting
                      ? null
                      : () async {
                          final name = nameController.text.trim();

                          if (name.isEmpty) {
                            _showMessage(
                              'Vui lòng nhập tên danh mục.',
                              isError: true,
                            );
                            return;
                          }

                          if (name.length > 100) {
                            _showMessage(
                              'Tên danh mục không được vượt quá 100 ký tự.',
                              isError: true,
                            );
                            return;
                          }

                          if (selectedRestaurantId == null) {
                            _showMessage(
                              'Vui lòng chọn nhà hàng.',
                              isError: true,
                            );
                            return;
                          }

                          final success = isEditing
                              ? await provider.updateCategory(
                                  id: category.danhMucMonAnId.toString(),
                                  name: name,
                                  description: descriptionController.text
                                      .trim(),
                                )
                              : await provider.createCategory(
                                  restaurantId: selectedRestaurantId!,
                                  name: name,
                                  description: descriptionController.text
                                      .trim(),
                                );

                          if (!dialogContext.mounted) return;

                          if (success) {
                            Navigator.pop(dialogContext);

                            if (mounted) {
                              _showMessage(
                                isEditing
                                    ? 'Cập nhật danh mục thành công.'
                                    : 'Thêm danh mục thành công.',
                              );
                            }
                          } else {
                            final error =
                                provider.errorMessage ?? 'Thao tác thất bại.';

                            if (mounted) {
                              _showMessage(error, isError: true);
                            }
                          }
                        },
                  child: Text(isEditing ? 'Cập nhật' : 'Thêm mới'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    descriptionController.dispose();
  }

  // ==========================================
  // XÓA DANH MỤC
  // ==========================================

  Future<void> _confirmDelete(FoodCategoryModel category) async {
    if (!category.coTheXoa) {
      _showMessage(
        'Danh mục đang có ${category.soLuongMonAn} món ăn nên không thể xóa.',
        isError: true,
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: Text(
            'Bạn có chắc chắn muốn xóa danh mục '
            '"${category.tenDanhMuc}" không?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<FoodCategoryProvider>();

    final success = await provider.deleteCategory(
      category.danhMucMonAnId.toString(),
    );

    if (!mounted) return;

    if (success) {
      _showMessage('Xóa danh mục thành công.');
    } else {
      _showMessage(
        provider.errorMessage ?? 'Không thể xóa danh mục.',
        isError: true,
      );
    }
  }

  // ==========================================
  // THAY ĐỔI TRẠNG THÁI
  // ==========================================

  Future<void> _toggleStatus(FoodCategoryModel category) async {
    final provider = context.read<FoodCategoryProvider>();

    final newStatus = !category.dangHoatDong;

    final success = await provider.updateCategoryStatus(
      id: category.danhMucMonAnId.toString(),
      status: newStatus,
    );

    if (!mounted) return;

    if (success) {
      _showMessage(
        newStatus ? 'Đã kích hoạt danh mục.' : 'Đã ngừng hoạt động danh mục.',
      );
    } else {
      _showMessage(
        provider.errorMessage ?? 'Không thể cập nhật trạng thái.',
        isError: true,
      );
    }
  }

  // ==========================================
  // GIAO DIỆN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Consumer<FoodCategoryProvider>(
      builder: (context, provider, child) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TIÊU ĐỀ
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quản lý danh mục món ăn',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Quản lý các danh mục món ăn của nhà hàng.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isLoadingRestaurants
                        ? null
                        : () => _showCategoryDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Thêm danh mục'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1565C0),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // THỐNG KÊ
              _buildStatistics(provider),

              const SizedBox(height: 24),

              // BỘ LỌC
              _buildFilters(provider),

              const SizedBox(height: 20),

              // BẢNG DỮ LIỆU
              Expanded(child: _buildTable(provider)),

              const SizedBox(height: 12),

              // PHÂN TRANG
              _buildPagination(provider),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // THỐNG KÊ
  // ==========================================

  Widget _buildStatistics(FoodCategoryProvider provider) {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            'Tổng danh mục',
            provider.total.toString(),
            Icons.category_outlined,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _statCard(
            'Đang hoạt động',
            provider.activeCount.toString(),
            Icons.check_circle_outline,
            Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _statCard(
            'Ngừng hoạt động',
            provider.inactiveCount.toString(),
            Icons.pause_circle_outline,
            Colors.orange,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _statCard(
            'Có thể xóa',
            provider.deletableCount.toString(),
            Icons.delete_outline,
            Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 23,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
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

  // ==========================================
  // BỘ LỌC VÀ TÌM KIẾM
  // ==========================================

  Widget _buildFilters(FoodCategoryProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 280,
            child: TextField(
              controller: _searchController,
              onSubmitted: provider.searchCategories,
              decoration: InputDecoration(
                hintText: 'Tìm tên danh mục...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Tìm kiếm',
                  onPressed: () {
                    provider.searchCategories(_searchController.text);
                  },
                  icon: const Icon(Icons.arrow_forward),
                ),
                border: const OutlineInputBorder(),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 12,
                ),
              ),
            ),
          ),

          SizedBox(
            width: 230,
            child: DropdownButtonFormField<int?>(
              value: provider.restaurantId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Nhà hàng',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Tất cả nhà hàng'),
                ),
                ..._restaurants.map((restaurant) {
                  return DropdownMenuItem<int?>(
                    value: restaurant.nhaHangId,
                    child: Text(
                      restaurant.tenNhaHang,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }),
              ],
              onChanged: provider.filterByRestaurant,
            ),
          ),

          SizedBox(
            width: 200,
            child: DropdownButtonFormField<String?>(
              value: provider.status,
              decoration: const InputDecoration(
                labelText: 'Trạng thái',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              items: const [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Tất cả trạng thái'),
                ),
                DropdownMenuItem<String?>(
                  value: 'true',
                  child: Text('Đang hoạt động'),
                ),
                DropdownMenuItem<String?>(
                  value: 'false',
                  child: Text('Ngừng hoạt động'),
                ),
              ],
              onChanged: provider.filterByStatus,
            ),
          ),

          OutlinedButton.icon(
            onPressed: () {
              _searchController.clear();
              provider.clearFilters();
            },
            icon: const Icon(Icons.filter_alt_off),
            label: const Text('Xóa bộ lọc'),
          ),

          IconButton(
            tooltip: 'Làm mới',
            onPressed: provider.isLoading ? null : provider.refreshCategories,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BẢNG DANH MỤC
  // ==========================================

  Widget _buildTable(FoodCategoryProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && provider.categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 45),
            const SizedBox(height: 12),
            Text(provider.errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: provider.fetchCategories,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (provider.categories.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.category_outlined, size: 55, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'Không tìm thấy danh mục món ăn.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(10),
      ),
      child: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
            columns: const [
              DataColumn(label: Text('ID')),
              DataColumn(label: Text('Tên danh mục')),
              DataColumn(label: Text('Nhà hàng')),
              DataColumn(label: Text('Mô tả')),
              DataColumn(label: Text('Số món ăn')),
              DataColumn(label: Text('Trạng thái')),
              DataColumn(label: Text('Thao tác')),
            ],
            rows: provider.categories.map((category) {
              return DataRow(
                cells: [
                  DataCell(Text(category.danhMucMonAnId.toString())),
                  DataCell(
                    SizedBox(
                      width: 160,
                      child: Text(
                        category.tenDanhMuc,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  DataCell(
                    SizedBox(
                      width: 170,
                      child: Text(
                        category.tenNhaHang ??
                            'Nhà hàng #${category.nhaHangId}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  DataCell(
                    SizedBox(
                      width: 200,
                      child: Text(
                        category.moTa?.isNotEmpty == true
                            ? category.moTa!
                            : 'Không có mô tả',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  DataCell(Text(category.soLuongMonAn.toString())),
                  DataCell(_statusBadge(category.dangHoatDong)),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Xem chi tiết',
                          icon: const Icon(
                            Icons.visibility_outlined,
                            color: Colors.blue,
                          ),
                          onPressed: () {
                            context.go(
                              '/food-categories/${category.danhMucMonAnId}',
                            );
                          },
                        ),
                        IconButton(
                          tooltip: 'Chỉnh sửa',
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.orange,
                          ),
                          onPressed: () {
                            _showCategoryDialog(category: category);
                          },
                        ),
                        IconButton(
                          tooltip: category.dangHoatDong
                              ? 'Ngừng hoạt động'
                              : 'Kích hoạt',
                          icon: Icon(
                            category.dangHoatDong
                                ? Icons.toggle_on
                                : Icons.toggle_off,
                            color: category.dangHoatDong
                                ? Colors.green
                                : Colors.grey,
                            size: 30,
                          ),
                          onPressed: provider.isUpdatingStatus
                              ? null
                              : () => _toggleStatus(category),
                        ),
                        IconButton(
                          tooltip: category.coTheXoa
                              ? 'Xóa danh mục'
                              : 'Không thể xóa vì còn món ăn',
                          icon: Icon(
                            Icons.delete_outline,
                            color: category.coTheXoa ? Colors.red : Colors.grey,
                          ),
                          onPressed: category.coTheXoa && !provider.isDeleting
                              ? () => _confirmDelete(category)
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // HIỂN THỊ TRẠNG THÁI
  // ==========================================

  Widget _statusBadge(bool isActive) {
    final color = isActive ? Colors.green : Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isActive ? 'Đang hoạt động' : 'Ngừng hoạt động',
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ==========================================
  // PHÂN TRANG
  // ==========================================

  Widget _buildPagination(FoodCategoryProvider provider) {
    return Row(
      children: [
        Text(
          'Tổng: ${provider.total} danh mục',
          style: const TextStyle(color: Colors.grey),
        ),
        const Spacer(),
        const Text('Số dòng: '),
        const SizedBox(width: 8),
        DropdownButton<int>(
          value: provider.limit,
          items: const [10, 20, 50, 100].map((value) {
            return DropdownMenuItem<int>(value: value, child: Text('$value'));
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              provider.changeLimit(value);
            }
          },
        ),
        const SizedBox(width: 20),
        Text('Trang ${provider.currentPage}/${provider.totalPages}'),
        IconButton(
          tooltip: 'Trang trước',
          onPressed: provider.currentPage > 1
              ? () => provider.goToPage(provider.currentPage - 1)
              : null,
          icon: const Icon(Icons.chevron_left),
        ),
        IconButton(
          tooltip: 'Trang sau',
          onPressed: provider.currentPage < provider.totalPages
              ? () => provider.goToPage(provider.currentPage + 1)
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
