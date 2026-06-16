import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/location_strings.dart';
import 'package:carwash/app/modules/booking/controllers/booking_location_controller.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CurrentLocationStatusCard extends StatelessWidget {
  const CurrentLocationStatusCard({required this.controller, super.key});

  final BookingLocationController controller;

  /// Builds the current-location status card and manual fetch action.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppDimensions.spacing16.w),
      decoration: BoxDecoration(
        color: AppColors.backgroundSoft,
        borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
      ),
      child: Obx(() {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Icon(Icons.my_location_rounded, color: AppColors.info),
            SizedBox(width: AppDimensions.spacing12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    LocationStrings.routeFromCurrentLocation,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SizedBox(height: AppDimensions.spacing4.h),
                  Text(
                    controller.currentLocationLabel,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppDimensions.spacing12.w),
            SizedBox(
              width: 132.w,
              child: AppButton(
                label: LocationStrings.useMyLocation,
                isExpanded: false,
                isLoading: controller.isFetchingCurrentLocation.value,
                onTap: controller.useCurrentLocation,
              ),
            ),
          ],
        );
      }),
    );
  }
}
