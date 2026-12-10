import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/food_category_model.dart';
import '../providers/food_category_provider.dart';

class FoodCategoryDetailScreen extends StatefulWidget {
  final String categoryId;

  const FoodCategoryDetailScreen({super.key, required this.categoryId});

  @override
  State<FoodCategoryDetailScreen> createState() =>
      _FoodCategoryDetailScreenState();
}

class _FoodCategoryDetailScreenState extends State<FoodCategoryDetailScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FoodCategoryProvider>().fetchCategoryDetail(
        widget.categoryId,
      );
    });
  }

  // ==========================================
  // THÔNG BÁO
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
  // LÀM MỚI CHI TIẾT
  // ==========================================

  Future<void> _refresh() async {
    final provider = context.read<FoodCategoryProvider>();

    final success = await provider.fetchCategoryDetail(widget.categoryId);

    if (!mounted) return;

    if (!success) {
      _showMessage(
        provider.errorMessage ?? 'Không thể tải thông tin danh mục.',
        isError: true,
      );
    }
  }

  // ==========================================
  // THAY ĐỔI TRẠNG THÁI
  // ==========================================

  Future<void> _toggleStatus(FoodCategoryModel category) async {
    final newStatus = !category.dangHoatDong;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xác nhận thay đổi trạng thái'),
          content: Text(
            newStatus
                ? 'Bạn có muốn kích hoạt danh mục "${category.tenDanhMuc}" không?'
                : 'Bạn có muốn ngừng hoạt động danh mục "${category.tenDanhMuc}" không?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Xác nhận'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<FoodCategoryProvider>();

    final success = await provider.updateCategoryStatus(
      id: category.danhMucMonAnId.toString(),
      status: newStatus,
    );

    if (!mounted) return;

    if (success) {
      _showMessage(
        newStatus
            ? 'Đã kích hoạt danh mục món ăn.'
            : 'Đã ngừng hoạt động danh mục món ăn.',
      );

      // Tải lại chi tiết để đồng bộ dữ liệu mới nhất.
      await provider.fetchCategoryDetail(widget.categoryId);
    } else {
      _showMessage(
        provider.errorMessage ?? 'Không thể cập nhật trạng thái.',
        isError: true,
      );
    }
  }

  // ==========================================
  // QUAY LẠI DANH SÁCH
  // ==========================================

  void _goBack() {
    context.go('/food-categories');
  }

  // ==========================================
  // GIAO DIỆN CHÍNH
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Consumer<FoodCategoryProvider>(
      builder: (context, provider, child) {
        final category = provider.selectedCategory;

        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TIÊU ĐỀ
              Row(
                children: [
                  IconButton(
                    tooltip: 'Quay lại',
                    onPressed: _goBack,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Chi tiết danh mục món ăn',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Thông tin chi tiết của danh mục.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Làm mới',
                    onPressed: provider.isDetailLoading ? null : _refresh,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // NỘI DUNG
              Expanded(child: _buildContent(provider, category)),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // NỘI DUNG CHI TIẾT
  // ==========================================

  Widget _buildContent(
    FoodCategoryProvider provider,
    FoodCategoryModel? category,
  ) {
    if (provider.isDetailLoading && category == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && category == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 55, color: Colors.red),
            const SizedBox(height: 12),
            Text(provider.errorMessage!),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
            TextButton(
              onPressed: _goBack,
              child: const Text('Quay lại danh sách'),
            ),
          ],
        ),
      );
    }

    if (category == null) {
      return const Center(child: Text('Không tìm thấy thông tin danh mục.'));
    }

    return Stack(
      children: [
        SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // THẺ TỔNG QUAN
              _buildOverviewCard(category),

              const SizedBox(height: 20),

              // THÔNG TIN CHI TIẾT
              _buildInformationCard(category),

              const SizedBox(height: 20),

              // THÔNG TIN MÓN ĂN
              _buildMenuItemCard(category),

              const SizedBox(height: 24),

              // CÁC NÚT THAO TÁC
              _buildActions(category, provider),
            ],
          ),
        ),

        if (provider.isDetailLoading)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(),
          ),
      ],
    );
  }

  // ==========================================
  // THẺ TỔNG QUAN
  // ==========================================

  Widget _buildOverviewCard(FoodCategoryModel category) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFF1565C0).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.category_outlined,
              color: Color(0xFF1565C0),
              size: 38,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.tenDanhMuc,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  category.tenNhaHang ?? 'Nhà hàng #${category.nhaHangId}',
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
          ),
          _statusBadge(category.dangHoatDong),
        ],
      ),
    );
  }

  // ==========================================
  // THÔNG TIN CHI TIẾT
  // ==========================================

  Widget _buildInformationCard(FoodCategoryModel category) {
    return _sectionCard(
      title: 'Thông tin danh mục',
      icon: Icons.info_outline,
      child: Column(
        children: [
          _informationRow('Mã danh mục', category.danhMucMonAnId.toString()),
          _informationRow('Tên danh mục', category.tenDanhMuc),
          _informationRow('Mã nhà hàng', category.nhaHangId.toString()),
          _informationRow(
            'Tên nhà hàng',
            category.tenNhaHang ?? 'Nhà hàng #${category.nhaHangId}',
          ),
          _informationRow(
            'Mô tả',
            category.moTa?.isNotEmpty == true
                ? category.moTa!
                : 'Không có mô tả',
            isLast: true,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // THÔNG TIN MÓN ĂN
  // ==========================================

  Widget _buildMenuItemCard(FoodCategoryModel category) {
    final hasItems = category.soLuongMonAn > 0;

    return _sectionCard(
      title: 'Thông tin món ăn',
      icon: Icons.restaurant_menu,
      child: Row(
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.fastfood_outlined,
              color: Colors.blue,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Số lượng món ăn',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 5),
                Text(
                  '${category.soLuongMonAn} món',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: hasItems
                  ? Colors.green.withValues(alpha: 0.1)
                  : Colors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              hasItems ? 'Đã có món ăn' : 'Chưa có món ăn',
              style: TextStyle(
                color: hasItems ? Colors.green : Colors.orange,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CÁC NÚT THAO TÁC
  // ==========================================

  Widget _buildActions(
    FoodCategoryModel category,
    FoodCategoryProvider provider,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          ElevatedButton.icon(
            onPressed: provider.isUpdatingStatus
                ? null
                : () => _toggleStatus(category),
            icon: Icon(
              category.dangHoatDong
                  ? Icons.pause_circle_outline
                  : Icons.check_circle_outline,
            ),
            label: Text(
              category.dangHoatDong ? 'Ngừng hoạt động' : 'Kích hoạt danh mục',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: category.dangHoatDong
                  ? Colors.orange
                  : Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            ),
          ),
          OutlinedButton.icon(
            onPressed: _goBack,
            icon: const Icon(Icons.arrow_back),
            label: const Text('Quay lại danh sách'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // WIDGET DÙNG CHUNG
  // ==========================================

  Widget _sectionCard({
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
        border: Border.all(color: Colors.grey.shade200),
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
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _informationRow(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(bool isActive) {
    final color = isActive ? Colors.green : Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isActive ? 'Đang hoạt động' : 'Ngừng hoạt động',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
