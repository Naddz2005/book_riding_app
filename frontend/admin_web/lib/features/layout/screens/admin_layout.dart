import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/admin_sidebar.dart';
import '../widgets/admin_header.dart';

class AdminLayout extends StatefulWidget {
  final Widget child;

  const AdminLayout({super.key, required this.child});

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  bool _isSidebarCollapsed = false;

  static const Map<String, Map<String, String>> _pageInfo = {
    '/dashboard': {
      'title': 'Dashboard',
      'subtitle': 'Tổng quan hoạt động hệ thống',
    },
    '/accounts': {
      'title': 'Quản lý tài khoản',
      'subtitle': 'Theo dõi và quản lý trạng thái tài khoản',
    },
    '/drivers': {
      'title': 'Quản lý tài xế',
      'subtitle': 'Quản lý và xét duyệt tài xế',
    },
    '/customers': {
      'title': 'Quản lý khách hàng',
      'subtitle': 'Theo dõi thông tin và trạng thái khách hàng',
    },
    '/orders': {
      'title': 'Quản lý đơn hàng',
      'subtitle': 'Theo dõi các đơn hàng trong hệ thống',
    },
    '/services': {
      'title': 'Quản lý dịch vụ',
      'subtitle': 'Quản lý các dịch vụ vận chuyển',
    },
    '/restaurants': {
      'title': 'Quản lý nhà hàng',
      'subtitle': 'Quản lý thông tin và trạng thái nhà hàng',
    },
    '/food-categories': {
      'title': 'Danh mục món ăn',
      'subtitle': 'Quản lý danh mục thực đơn nhà hàng',
    },
    '/menu-items': {
      'title': 'Quản lý món ăn',
      'subtitle': 'Quản lý thực đơn và trạng thái kinh doanh',
    },
    '/profile': {
      'title': 'Hồ sơ Admin',
      'subtitle': 'Quản lý thông tin tài khoản quản trị',
    },
  };

  @override
  Widget build(BuildContext context) {
    final currentRoute = GoRouterState.of(context).matchedLocation;
    final page = _pageInfo[currentRoute] ?? _pageInfo['/dashboard']!;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SafeArea(
        child: Row(
          children: [
            AdminSidebar(
              isCollapsed: _isSidebarCollapsed,
              onToggle: () {
                setState(() {
                  _isSidebarCollapsed = !_isSidebarCollapsed;
                });
              },
            ),
            Expanded(
              child: Column(
                children: [
                  AdminHeader(
                    title: page['title']!,
                    subtitle: page['subtitle']!,
                    onMenuPressed: () {
                      setState(() {
                        _isSidebarCollapsed = !_isSidebarCollapsed;
                      });
                    },
                  ),
                  Expanded(child: ClipRect(child: widget.child)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Màn hình tạm thời cho những chức năng chưa được xây dựng.
class AdminPlaceholderScreen extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const AdminPlaceholderScreen({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480),
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(36),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8EDF3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, size: 38, color: const Color(0xFF1565C0)),
            ),
            const SizedBox(height: 22),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF64748B),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 20),
            const Chip(
              avatar: Icon(
                Icons.construction_outlined,
                size: 16,
                color: Color(0xFF1565C0),
              ),
              label: Text('Đang phát triển'),
              backgroundColor: Color(0xFFEAF2FF),
              side: BorderSide.none,
            ),
          ],
        ),
      ),
    );
  }
}
