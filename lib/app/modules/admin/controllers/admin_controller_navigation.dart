part of 'admin_controller.dart';

extension AdminControllerNavigation on AdminController {
  /// Opens the admin dashboard route.
  void openDashboard() => _openAdminRoute(AppRoutes.adminDashboard);

  /// Opens the admin bookings route.
  void openBookings() => _openAdminRoute(AppRoutes.adminBookings);

  /// Opens the admin users route.
  void openUsers() => _openAdminRoute(AppRoutes.adminUsers);

  /// Opens the admin payments route.
  void openPayments() => _openAdminRoute(AppRoutes.adminPayments);

  void _openAdminRoute(String route) {
    if (Get.currentRoute != route) {
      Get.offNamed(route);
    }
  }
}
