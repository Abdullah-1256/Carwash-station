import 'package:carwash/app/core/constants/admin_strings.dart';
import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/services/auth_service.dart';
import 'package:carwash/app/modules/admin/controllers/admin_controller.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class AdminDrawer extends StatelessWidget {
  const AdminDrawer({required this.currentRoute, super.key});

  final String currentRoute;

  /// Builds the admin side drawer navigation.
  @override
  Widget build(BuildContext context) {
    final AuthService authService = Get.find<AuthService>();
    final AdminController controller = Get.find<AdminController>();
    final String selectedRoute = currentRoute == AppRoutes.adminBookingDetail
        ? AppRoutes.adminBookings
        : currentRoute;
    return Drawer(
      child: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.all(AppDimensions.spacing20.w),
              child: Row(
                children: <Widget>[
                  AppAvatar(
                    name:
                        authService.currentUser.value?.name ??
                        AdminStrings.adminTab,
                    imageUrl: authService.currentUser.value?.avatarUrl ?? '',
                    size: AppDimensions.spacing48,
                  ),
                  SizedBox(width: AppDimensions.spacing12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          authService.currentUser.value?.name ??
                              AdminStrings.adminTab,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        SizedBox(height: AppDimensions.spacing4.h),
                        Text(
                          authService.currentUser.value?.email ?? '',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            _tile(
              context,
              title: AdminStrings.dashboardTitle,
              route: AppRoutes.adminDashboard,
              icon: Icons.grid_view_rounded,
              selectedRoute: selectedRoute,
              onTap: controller.openDashboard,
            ),
            _tile(
              context,
              title: AdminStrings.bookingsTitle,
              route: AppRoutes.adminBookings,
              icon: Icons.calendar_month_rounded,
              selectedRoute: selectedRoute,
              onTap: controller.openBookings,
            ),
            _tile(
              context,
              title: AdminStrings.usersTitle,
              route: AppRoutes.adminUsers,
              icon: Icons.people_alt_rounded,
              selectedRoute: selectedRoute,
              onTap: controller.openUsers,
            ),
            _tile(
              context,
              title: AdminStrings.paymentsTitle,
              route: AppRoutes.adminPayments,
              icon: Icons.payments_rounded,
              selectedRoute: selectedRoute,
              onTap: controller.openPayments,
            ),
            const Spacer(),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(
                Icons.logout_rounded,
                color: AppColors.danger,
              ),
              title: const Text(AppStrings.logout),
              onTap: controller.logout,
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context, {
    required String title,
    required String route,
    required IconData icon,
    required String selectedRoute,
    required VoidCallback onTap,
  }) {
    final bool selected = selectedRoute == route;
    return ListTile(
      leading: Icon(
        icon,
        color: selected ? AppColors.primary : AppColors.textSecondary,
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: selected ? AppColors.primary : AppColors.textPrimary,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      selected: selected,
      selectedTileColor: AppColors.primaryLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
      ),
      onTap: () {
        Get.back<void>();
        onTap();
      },
    );
  }
}
