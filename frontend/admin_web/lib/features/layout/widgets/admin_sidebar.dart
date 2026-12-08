import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminSidebar extends StatelessWidget {
  final bool isCollapsed;
  final VoidCallback onToggle;

  const AdminSidebar({
    super.key,
    required this.isCollapsed,
    required this.onToggle,
  });

  static const Color primaryColor = Color(0xFF1565C0);

  static const List<_MenuItem> _menuItems = [
    _MenuItem(
      title: 'Dashboard',
      icon: Icons.dashboard_outlined,
      route: '/dashboard',
    ),
    _MenuItem(
      title: 'Quản lý tài khoản',
      icon: Icons.manage_accounts_outlined,
      route: '/accounts',
    ),
    _MenuItem(
      title: 'Quản lý tài xế',
      icon: Icons.directions_car_outlined,
      route: '/drivers',
    ),
    _MenuItem(
      title: 'Quản lý khách hàng',
      icon: Icons.people_outline,
      route: '/customers',
    ),
    _MenuItem(
      title: 'Quản lý đơn hàng',
      icon: Icons.receipt_long_outlined,
      route: '/orders',
    ),
    _MenuItem(
      title: 'Quản lý dịch vụ',
      icon: Icons.miscellaneous_services_outlined,
      route: '/services',
    ),
    _MenuItem(
      title: 'Quản lý nhà hàng',
      icon: Icons.restaurant_outlined,
      route: '/restaurants',
    ),
    _MenuItem(
      title: 'Danh mục món ăn',
      icon: Icons.category_outlined,
      route: '/food-categories',
    ),
    _MenuItem(
      title: 'Quản lý món ăn',
      icon: Icons.fastfood_outlined,
      route: '/menu-items',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final currentRoute = GoRouterState.of(context).matchedLocation;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: isCollapsed ? 76 : 260,
      color: Colors.white,
      child: Column(
        children: [
          _buildBrand(),
          const Divider(height: 1, color: Color(0xFFE8EDF3)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
              children: [
                if (!isCollapsed)
                  const Padding(
                    padding: EdgeInsets.only(left: 12, bottom: 12),
                    child: Text(
                      'MENU CHÍNH',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ..._menuItems.map((item) {
                  final selected = currentRoute == item.route;

                  return _buildMenuItem(context, item, selected);
                }),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE8EDF3)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => context.go('/profile'),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: currentRoute == '/profile'
                      ? const Color(0xFFEAF2FF)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: isCollapsed
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.account_circle_outlined,
                      color: Color(0xFF64748B),
                    ),
                    if (!isCollapsed) ...[
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Hồ sơ Admin',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: isCollapsed ? 'Mở rộng menu' : 'Thu gọn menu',
            onPressed: onToggle,
            icon: Icon(
              isCollapsed
                  ? Icons.keyboard_double_arrow_right
                  : Icons.keyboard_double_arrow_left,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildBrand() {
    return SizedBox(
      height: 76,
      child: Row(
        mainAxisAlignment: isCollapsed
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.local_taxi_rounded, color: primaryColor, size: 32),
          if (!isCollapsed) ...[
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'RIDE BOOKING\nADMIN',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xFF1E293B),
                  height: 1.4,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, _MenuItem item, bool selected) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Tooltip(
        message: isCollapsed ? item.title : '',
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => context.go(item.route),
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFEAF2FF) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: isCollapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Icon(
                  item.icon,
                  size: 21,
                  color: selected ? primaryColor : const Color(0xFF64748B),
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: selected
                            ? primaryColor
                            : const Color(0xFF475569),
                      ),
                    ),
                  ),
                  if (selected)
                    Container(
                      width: 4,
                      height: 22,
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItem {
  final String title;
  final IconData icon;
  final String route;

  const _MenuItem({
    required this.title,
    required this.icon,
    required this.route,
  });
}
