import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/modules/booking/controllers/booking_controller.dart';
import 'package:carwash/app/modules/booking/views/widgets/booking_card.dart';
import 'package:carwash/app/modules/home/views/widgets/home_bottom_nav_bar.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_empty_state.dart';
import 'package:carwash/app/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class BookingsView extends GetView<BookingController> {
  const BookingsView({super.key});

  /// Builds the booking history screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const HomeBottomNavBar(
        currentRoute: AppRoutes.bookings,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppDimensions.spacing20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  InkWell(
                    onTap: () => Get.back<void>(),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radius16.r,
                    ),
                    child: Container(
                      width: 42.w,
                      height: 42.w,
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                      ),
                    ),
                  ),
                  SizedBox(width: AppDimensions.spacing16.w),
                  Text(
                    AppStrings.bookings,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing20.h),
              Obx(
                () => Row(
                  children:
                      <String>[
                            AppStrings.upcoming,
                            AppStrings.completed,
                            AppStrings.cancelled,
                          ]
                          .map(
                            (String tab) => Expanded(
                              child: InkWell(
                                onTap: () => controller.selectBookingTab(tab),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    vertical: AppDimensions.spacing12.h,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color:
                                            controller
                                                    .selectedBookingTab
                                                    .value ==
                                                tab
                                            ? AppColors.primary
                                            : AppColors.divider,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    tab,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color:
                                              controller
                                                      .selectedBookingTab
                                                      .value ==
                                                  tab
                                              ? AppColors.textPrimary
                                              : AppColors.textSecondary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                ),
              ),
              SizedBox(height: AppDimensions.spacing16.h),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value &&
                      controller.bookings.isEmpty) {
                    return const AppLoader();
                  }
                  if (controller.filteredBookings.isEmpty) {
                    return const AppEmptyState(
                      title: AppStrings.emptyMessage,
                      subtitle: 'Try a different booking tab.',
                    );
                  }
                  return ListView.separated(
                    itemCount: controller.filteredBookings.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(height: AppDimensions.spacing12.h),
                    itemBuilder: (BuildContext context, int index) {
                      final booking = controller.filteredBookings[index];
                      return BookingCard(
                        booking: booking,
                        onTrack: () => controller.openTracking(booking),
                        onReview: booking.status == AppStrings.upcoming
                            ? () {}
                            : () => controller.openReview(booking),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
