import 'package:carwash/app/core/constants/admin_strings.dart';
import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/modules/admin/controllers/admin_controller.dart';
import 'package:carwash/app/modules/admin/views/widgets/admin_booking_card.dart';
import 'package:carwash/app/modules/admin/views/widgets/admin_page_scaffold.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_empty_state.dart';
import 'package:carwash/app/widgets/app_error_state.dart';
import 'package:carwash/app/widgets/app_loader.dart';
import 'package:carwash/app/widgets/app_metric_card.dart';
import 'package:carwash/app/widgets/responsive_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class AdminDashboardView extends GetView<AdminController> {
  const AdminDashboardView({super.key});

  /// Builds the admin dashboard home screen.
  @override
  Widget build(BuildContext context) {
    return AdminPageScaffold(
      title: AdminStrings.dashboardTitle,
      currentRoute: AppRoutes.adminDashboard,
      child: Obx(() {
        if (controller.isLoading.value && controller.bookings.isEmpty) {
          return const AppLoader();
        }
        if (controller.errorMessage.isNotEmpty && controller.bookings.isEmpty) {
          return AppErrorState(
            message: controller.errorMessage.value,
            onRetry: () => controller.loadAdminData(forceRefresh: true),
          );
        }
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => controller.loadAdminData(forceRefresh: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: <Widget>[
              _welcomeCard(context),
              SizedBox(height: AppDimensions.spacing16.h),
              ResponsiveGrid(
                mobileCrossAxisCount: 2,
                tabletCrossAxisCount: 2,
                desktopCrossAxisCount: 4,
                childAspectRatio: 1.05,
                children: <Widget>[
                  _metricCard(
                    label: AdminStrings.totalBookings,
                    value: '${controller.dashboardStats.totalBookings}',
                    icon: Icons.receipt_long_rounded,
                    color: AppColors.info,
                  ),
                  _metricCard(
                    label: AdminStrings.todaysBookings,
                    value: '${controller.dashboardStats.todaysBookings}',
                    icon: Icons.today_rounded,
                    color: AppColors.success,
                  ),
                  _metricCard(
                    label: AdminStrings.totalRevenue,
                    value:
                        'Rs ${controller.dashboardStats.totalRevenue.toStringAsFixed(0)}',
                    icon: Icons.account_balance_wallet_rounded,
                    color: AppColors.accent,
                  ),
                  _metricCard(
                    label: AdminStrings.pendingBookings,
                    value: '${controller.dashboardStats.pendingBookings}',
                    icon: Icons.pending_actions_rounded,
                    color: AppColors.danger,
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing20.h),
              Text(
                AdminStrings.recentBookings,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: AppDimensions.spacing12.h),
              if (controller.recentBookings.isEmpty)
                const AppEmptyState(
                  title: AdminStrings.noBookings,
                  subtitle: AdminStrings.dashboardBookingsSubtitle,
                )
              else
                ...controller.recentBookings.map((booking) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: AppDimensions.spacing12.h),
                    child: AdminBookingCard(
                      booking: booking,
                      dateTimeLabel: controller.formatDateTime(
                        booking.scheduledAt,
                      ),
                      onTap: () => controller.openBookingDetail(booking),
                    ),
                  );
                }),
            ],
          ),
        );
      }),
    );
  }

  Widget _welcomeCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppDimensions.spacing20.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: AppColors.bannerGradient),
        borderRadius: BorderRadius.circular(AppDimensions.radius24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            AdminStrings.welcomeBack,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.surface.withValues(alpha: 0.86),
            ),
          ),
          SizedBox(height: AppDimensions.spacing8.h),
          Text(
            controller.adminName,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.surface,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: AppDimensions.spacing8.h),
          Text(
            AdminStrings.dashboardIntro,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.surface.withValues(alpha: 0.84),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return AppMetricCard(
      label: label,
      value: value,
      icon: icon,
      backgroundColor: color.withValues(alpha: 0.12),
      foregroundColor: color,
      iconBackgroundColor: color.withValues(alpha: 0.18),
      borderColor: color.withValues(alpha: 0.22),
    );
  }
}
