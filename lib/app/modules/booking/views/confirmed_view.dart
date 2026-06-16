import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/booking_model.dart';
import 'package:carwash/app/modules/booking/controllers/booking_controller.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ConfirmedView extends GetView<BookingController> {
  const ConfirmedView({super.key});

  /// Builds the booking success screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          final BookingModel? booking =
              controller.activeBooking ??
              controller.bookings.firstWhereOrNull((BookingModel _) => true);
          return Padding(
            padding: EdgeInsets.all(AppDimensions.spacing24.w),
            child: Column(
              children: <Widget>[
                const Spacer(),
                Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Container(
                      width: 148.w,
                      height: 148.w,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 108.w,
                      height: 108.w,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary,
                          width: 4.w,
                        ),
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: AppDimensions.spacing56.sp,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppDimensions.spacing32.h),
                Text(
                  AppStrings.bookingConfirmed,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                SizedBox(height: AppDimensions.spacing12.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacing12.w,
                    vertical: AppDimensions.spacing8.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radius24.r,
                    ),
                  ),
                  child: Text(
                    '${AppStrings.bookingIdLabel} ${booking?.id ?? controller.latestBookingId.value}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SizedBox(height: AppDimensions.spacing20.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(AppDimensions.spacing20.w),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radius20.r,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        booking?.schedule ?? AppStrings.etaArrival,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: AppDimensions.spacing8.h),
                      Text(
                        booking?.address ?? AppStrings.currentLocation,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      SizedBox(height: AppDimensions.spacing8.h),
                      Text(
                        Helpers.formatCurrency(booking?.amount ?? 0),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: AppDimensions.spacing16.h),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: AppButton(
                              label: AppStrings.trackLive,
                              onTap: controller.openTracking,
                            ),
                          ),
                          SizedBox(width: AppDimensions.spacing12.w),
                          Expanded(
                            child: AppButton(
                              label: AppStrings.viewDetails,
                              variant: ButtonVariant.secondary,
                              onTap: controller.openBookings,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                AppButton(
                  label: AppStrings.continueText,
                  onTap: controller.openBookings,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
