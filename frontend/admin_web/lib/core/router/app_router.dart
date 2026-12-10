import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/food_categories/screens/food_categories_screen.dart';
import '../../features/layout/screens/admin_layout.dart';
import '../../features/accounts/screens/accounts_screen.dart';
import '../../features/drivers/screens/drivers_screen.dart';
import '../../features/drivers/screens/driver_detail_screen.dart';
import '../../features/customers/screens/customer_detail_screen.dart';
import '../../features/customers/screens/customers_screen.dart';
import '../../features/menu_items/screens/menu_item_detail_screen.dart';
import '../../features/menu_items/screens/menu_items_screen.dart';
import '../../features/orders/screens/orders_screen.dart';
import '../../features/orders/screens/order_detail_screen.dart';
import '../../features/services/screens/services_screen.dart';
import '../../features/services/screens/service_detail_screen.dart';
import '../../features/restaurants/screens/restaurants_screen.dart';
import '../../features/restaurants/screens/restaurant_detail_screen.dart';
import '../../features/food_categories/screens/food_category_detail_screen.dart';

class AppRouter {
  AppRouter._();

  static GoRouter create(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: authProvider,

      redirect: (context, state) {
        final location = state.matchedLocation;

        if (authProvider.isInitializing) {
          return location == '/' ? null : '/';
        }

        final isLoggedIn = authProvider.isAuthenticated;
        final isLoginPage = location == '/login';

        if (!isLoggedIn) {
          return isLoginPage ? null : '/login';
        }

        if (isLoginPage || location == '/') {
          return '/dashboard';
        }

        return null;
      },

      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
        ),

        GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),

        ShellRoute(
          builder: (context, state, child) {
            return AdminLayout(child: child);
          },
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (_, _) => const DashboardScreen(),
            ),
            GoRoute(
              path: '/accounts',
              builder: (context, state) => const AccountsScreen(),
            ),
            GoRoute(
              path: '/drivers',
              builder: (context, state) => const DriversScreen(),
            ),
            GoRoute(
              path: '/drivers/:id',
              builder: (context, state) {
                final driverId = state.pathParameters['id']!;

                return DriverDetailScreen(driverId: driverId);
              },
            ),
            GoRoute(
              path: '/customers',
              builder: (context, state) => const CustomersScreen(),
            ),
            GoRoute(
              path: '/customers/:id',
              builder: (context, state) =>
                  CustomerDetailScreen(customerId: state.pathParameters['id']!),
            ),
            GoRoute(path: '/orders', builder: (_, _) => const OrdersScreen()),
            GoRoute(
              path: '/orders/:id',
              builder: (context, state) {
                final orderId = state.pathParameters['id']!;
                return OrderDetailScreen(orderId: orderId);
              },
            ),
            GoRoute(
              path: '/services',
              builder: (_, _) => const ServicesScreen(),
            ),
            GoRoute(
              path: '/services/:id',
              builder: (context, state) {
                return ServiceDetailScreen(
                  serviceId: state.pathParameters['id']!,
                );
              },
            ),
            GoRoute(
              path: '/restaurants',
              builder: (context, state) => const RestaurantsScreen(),
            ),

            GoRoute(
              path: '/restaurants/:id',
              builder: (context, state) => RestaurantDetailScreen(
                restaurantId: state.pathParameters['id']!,
              ),
            ),
            GoRoute(
              path: '/food-categories',
              builder: (context, state) => const FoodCategoriesScreen(),
            ),
            GoRoute(
              path: '/food-categories/:id',
              builder: (context, state) {
                final id = state.pathParameters['id']!;

                return FoodCategoryDetailScreen(categoryId: id);
              },
            ),
            GoRoute(
              path: '/menu-items',
              builder: (context, state) => const MenuItemsScreen(),
            ),

            GoRoute(
              path: '/menu-items/:id',
              builder: (context, state) {
                final id = state.pathParameters['id']!;

                return MenuItemDetailScreen(id: id);
              },
            ),
            GoRoute(
              path: '/profile',
              builder: (_, _) => const AdminPlaceholderScreen(
                title: 'Hồ sơ Admin',
                description:
                    'Cập nhật thông tin cá nhân và đổi mật khẩu quản trị.',
                icon: Icons.account_circle_outlined,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
