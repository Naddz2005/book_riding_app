import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../restaurants/models/restaurant_model.dart';
import '../../restaurants/services/restaurant_service.dart';

import '../../food_categories/models/food_category_model.dart';
import '../../food_categories/services/food_category_service.dart';

import '../providers/menu_item_provider.dart';

class MenuItemsScreen extends StatefulWidget {
  const MenuItemsScreen({super.key});

  @override
  State<MenuItemsScreen> createState() => _MenuItemsScreenState();
}

class _MenuItemsScreenState extends State<MenuItemsScreen> {
  final TextEditingController _searchController = TextEditingController();

  final RestaurantService _restaurantService = RestaurantService();

  final FoodCategoryService _categoryService = FoodCategoryService();

  Timer? _searchDebounce;

  List<RestaurantModel> _restaurants = [];
  List<FoodCategoryModel> _categories = [];

  bool _isLoadingFilters = false;
  String? _filterError;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  // ==========================================
  // TẢI DỮ LIỆU BAN ĐẦU
  // ==========================================

  Future<void> _loadInitialData() async {
    await Future.wait([
      context.read<MenuItemProvider>().fetchMenuItems(),
      _loadFilterData(),
    ]);
  }

  // ==========================================
  // TẢI DANH SÁCH NHÀ HÀNG VÀ DANH MỤC
  // ==========================================

  Future<void> _loadFilterData() async {
    if (mounted) {
      setState(() {
        _isLoadingFilters = true;
        _filterError = null;
      });
    }

    try {
      final results = await Future.wait([
        _restaurantService.getRestaurants(page: 1, limit: 100),
        _categoryService.getCategories(page: 1, limit: 100),
      ]);

      final restaurantResult = results[0] as Map<String, dynamic>;

      final categoryResult = results[1] as Map<String, dynamic>;

      final restaurantList =
          restaurantResult['restaurants'] as List<RestaurantModel>? ?? [];

      final categoryList =
          categoryResult['categories'] as List<FoodCategoryModel>? ?? [];

      if (!mounted) return;

      setState(() {
        _restaurants = restaurantList;
        _categories = categoryList;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _filterError = 'Không thể tải dữ liệu bộ lọc: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingFilters = false;
        });
      }
    }
  }

  // ==========================================
  // TÌM KIẾM CÓ DEBOUNCE
  // ==========================================

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;

      context.read<MenuItemProvider>().searchMenuItems(value);
    });
  }

  // ==========================================
  // LỌC THEO NHÀ HÀNG
  // ==========================================

  Future<void> _onRestaurantChanged(int? value) async {
    await context.read<MenuItemProvider>().filterByRestaurant(value);

    if (!mounted) return;

    // Nếu đang chọn nhà hàng cụ thể,
    // bỏ bộ lọc danh mục nếu danh mục không thuộc nhà hàng đó.
    final provider = context.read<MenuItemProvider>();

    if (value != null && provider.categoryId != null) {
      final selectedCategory = _categories.where(
        (category) => category.danhMucMonAnId == provider.categoryId,
      );

      if (selectedCategory.isNotEmpty &&
          selectedCategory.first.nhaHangId != value) {
        await provider.filterByCategory(null);
      }
    }
  }

  // ==========================================
  // LỌC THEO DANH MỤC
  // ==========================================

  Future<void> _onCategoryChanged(int? value) async {
    await context.read<MenuItemProvider>().filterByCategory(value);
  }

  // ==========================================
  // LỌC THEO TRẠNG THÁI
  // ==========================================

  Future<void> _onStatusChanged(String? value) async {
    bool? status;

    if (value == 'true') {
      status = true;
    } else if (value == 'false') {
      status = false;
    }

    await context.read<MenuItemProvider>().filterByStatus(status);
  }

  // ==========================================
  // XÓA BỘ LỌC
  // ==========================================

  Future<void> _clearFilters() async {
    _searchDebounce?.cancel();
    _searchController.clear();

    await context.read<MenuItemProvider>().clearFilters();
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
  // HIỂN THỊ TRẠNG THÁI
  // ==========================================

  Widget _buildStatus(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isActive
            ? Colors.green.withValues(alpha: 0.10)
            : Colors.red.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isActive ? 'Đang kinh doanh' : 'Ngừng kinh doanh',
        style: TextStyle(
          color: isActive ? Colors.green : Colors.red,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ==========================================
  // THẺ THỐNG KÊ
  // ==========================================

  Widget _buildStatCard({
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
          border: Border.all(color: Colors.grey.shade200),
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
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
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

  // ==========================================
  // BẢNG DANH SÁCH MÓN ĂN
  // ==========================================

  Widget _buildMenuItemTable(MenuItemProvider provider) {
    if (provider.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(50),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (provider.errorMessage != null && provider.menuItems.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(30),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.error_outline, size: 45, color: Colors.red),
              const SizedBox(height: 12),
              Text(provider.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: provider.refreshMenuItems,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.menuItems.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(45),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.restaurant_menu,
                size: 55,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              Text(
                'Không tìm thấy món ăn nào',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
        dataRowMinHeight: 65,
        dataRowMaxHeight: 75,
        columnSpacing: 28,
        columns: const [
          DataColumn(label: Text('ID')),
          DataColumn(label: Text('Tên món ăn')),
          DataColumn(label: Text('Danh mục')),
          DataColumn(label: Text('Nhà hàng')),
          DataColumn(label: Text('Giá bán')),
          DataColumn(label: Text('Trạng thái')),
          DataColumn(label: Text('Thao tác')),
        ],
        rows: provider.menuItems.map((item) {
          return DataRow(
            cells: [
              DataCell(Text('#${item.monAnId}')),
              DataCell(
                SizedBox(
                  width: 180,
                  child: Text(
                    item.tenMonAn,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              DataCell(
                SizedBox(
                  width: 150,
                  child: Text(
                    item.tenDanhMuc ?? 'Chưa có danh mục',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              DataCell(
                SizedBox(
                  width: 160,
                  child: Text(
                    item.tenNhaHang ?? 'Không xác định',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              DataCell(
                Text(
                  _formatPrice(item.gia),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1565C0),
                  ),
                ),
              ),
              DataCell(_buildStatus(item.dangKinhDoanh)),
              DataCell(
                IconButton(
                  tooltip: 'Xem chi tiết',
                  icon: const Icon(
                    Icons.visibility_outlined,
                    color: Color(0xFF1565C0),
                  ),
                  onPressed: () {
                    context.go('/menu-items/${item.monAnId}');
                  },
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // ==========================================
  // PHÂN TRANG
  // ==========================================

  Widget _buildPagination(MenuItemProvider provider) {
    final pagination = provider.pagination;

    final start = pagination.total == 0
        ? 0
        : (pagination.page - 1) * pagination.limit + 1;

    final end = pagination.total == 0
        ? 0
        : (start + provider.menuItems.length - 1);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          Text(
            'Hiển thị $start - $end trong ${pagination.total} món ăn',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Số dòng:'),
              const SizedBox(width: 8),

              DropdownButton<int>(
                value: provider.limit,
                underline: const SizedBox(),
                items: const [10, 20, 50, 100].map((value) {
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text('$value'),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    provider.changeLimit(value);
                  }
                },
              ),

              const SizedBox(width: 12),

              IconButton(
                tooltip: 'Trang trước',
                onPressed: provider.hasPreviousPage
                    ? () => provider.goToPage(provider.currentPage - 1)
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),

              Text(
                '${provider.currentPage}/${provider.totalPages == 0 ? 1 : provider.totalPages}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),

              IconButton(
                tooltip: 'Trang sau',
                onPressed: provider.hasNextPage
                    ? () => provider.goToPage(provider.currentPage + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // GIAO DIỆN CHÍNH
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Consumer<MenuItemProvider>(
      builder: (context, provider, child) {
        final activeCount = provider.menuItems
            .where((item) => item.dangKinhDoanh)
            .length;

        final inactiveCount = provider.menuItems.length - activeCount;

        final filteredCategories = _categories.where((category) {
          if (provider.restaurantId == null) {
            return true;
          }

          return category.nhaHangId == provider.restaurantId;
        }).toList();

        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: provider.refreshMenuItems,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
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
                                'Quản lý món ăn',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Quản lý danh sách món ăn của các nhà hàng',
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
                          onPressed: provider.refreshMenuItems,
                          icon: const Icon(Icons.refresh),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // THỐNG KÊ
                    Row(
                      children: [
                        _buildStatCard(
                          title: 'Tổng món ăn',
                          value: '${provider.totalItems}',
                          icon: Icons.restaurant_menu,
                          color: const Color(0xFF1565C0),
                        ),
                        const SizedBox(width: 14),
                        _buildStatCard(
                          title: 'Đang kinh doanh (trang này)',
                          value: '$activeCount',
                          icon: Icons.check_circle_outline,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 14),
                        _buildStatCard(
                          title: 'Ngừng kinh doanh (trang này)',
                          value: '$inactiveCount',
                          icon: Icons.pause_circle_outline,
                          color: Colors.orange,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // BỘ LỌC
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tìm kiếm và bộ lọc',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 16),

                          TextField(
                            controller: _searchController,
                            onChanged: _onSearchChanged,
                            decoration: InputDecoration(
                              hintText: 'Tìm theo tên hoặc mô tả món ăn...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        _onSearchChanged('');
                                      },
                                      icon: const Icon(Icons.close),
                                    )
                                  : null,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isWide = constraints.maxWidth >= 850;

                              final fields = [
                                Expanded(
                                  child: DropdownButtonFormField<int?>(
                                    value: provider.restaurantId,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Nhà hàng',
                                      border: OutlineInputBorder(),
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
                                    onChanged: _isLoadingFilters
                                        ? null
                                        : _onRestaurantChanged,
                                  ),
                                ),

                                Expanded(
                                  child: DropdownButtonFormField<int?>(
                                    value: provider.categoryId,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Danh mục',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: [
                                      const DropdownMenuItem<int?>(
                                        value: null,
                                        child: Text('Tất cả danh mục'),
                                      ),
                                      ...filteredCategories.map((category) {
                                        return DropdownMenuItem<int?>(
                                          value: category.danhMucMonAnId,
                                          child: Text(
                                            category.tenDanhMuc,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }),
                                    ],
                                    onChanged: _isLoadingFilters
                                        ? null
                                        : _onCategoryChanged,
                                  ),
                                ),

                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: provider.status == null
                                        ? 'all'
                                        : provider.status.toString(),
                                    decoration: const InputDecoration(
                                      labelText: 'Trạng thái',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'all',
                                        child: Text('Tất cả trạng thái'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'true',
                                        child: Text('Đang kinh doanh'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'false',
                                        child: Text('Ngừng kinh doanh'),
                                      ),
                                    ],
                                    onChanged: _onStatusChanged,
                                  ),
                                ),
                              ];

                              if (isWide) {
                                return Row(
                                  children: [
                                    for (int i = 0; i < fields.length; i++) ...[
                                      fields[i],
                                      if (i != fields.length - 1)
                                        const SizedBox(width: 12),
                                    ],
                                  ],
                                );
                              }

                              return Column(
                                children: [
                                  for (final field in fields)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: field,
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),

                          if (_filterError != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              _filterError!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ],

                          const SizedBox(height: 12),

                          Align(
                            alignment: Alignment.centerRight,
                            child: OutlinedButton.icon(
                              onPressed: _clearFilters,
                              icon: const Icon(Icons.filter_alt_off),
                              label: const Text('Xóa bộ lọc'),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // BẢNG DỮ LIỆU
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Danh sách món ăn',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${provider.totalItems} món ăn',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Divider(height: 1),

                          _buildMenuItemTable(provider),

                          const Divider(height: 1),

                          _buildPagination(provider),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
