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
import 'package:carwash/app/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class AdminBookingsView extends GetView<AdminController> {
  const AdminBookingsView({super.key});

  /// Builds the all bookings management screen.
  @override
  Widget build(BuildContext context) {
    return AdminPageScaffold(
      title: AdminStrings.bookingsTitle,
      currentRoute: AppRoutes.adminBookings,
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
              AppTextField(
                hintText: AdminStrings.searchCustomers,
                prefixIcon: Icons.search_rounded,
                onChanged: controller.setBookingSearchQuery,
              ),
              SizedBox(height: AppDimensions.spacing12.h),
              Wrap(
                spacing: AppDimensions.spacing8.w,
                runSpacing: AppDimensions.spacing8.h,
                children: controller.bookingStatusOptions.map((String option) {
                  return ChoiceChip(
                    label: Text(option),
                    selected: controller.selectedBookingStatus.value == option,
                    selectedColor: AppColors.primaryLight,
                    labelStyle: TextStyle(
                      color: controller.selectedBookingStatus.value == option
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                    onSelected: (_) => controller.setBookingStatus(option),
                  );
                }).toList(),
              ),
              SizedBox(height: AppDimensions.spacing16.h),
              if (controller.filteredBookings.isEmpty)
                const AppEmptyState(
                  title: AdminStrings.noBookings,
                  subtitle: AdminStrings.bookingsEmptySubtitle,
                )
              else
                ...controller.filteredBookings.map((booking) {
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
}
