import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/constants/location_strings.dart';
import 'package:carwash/app/data/models/location_model.dart';
import 'package:carwash/app/modules/booking/controllers/booking_controller.dart';
import 'package:carwash/app/modules/booking/controllers/booking_location_controller.dart';
import 'package:carwash/app/modules/booking/views/widgets/current_location_status_card.dart';
import 'package:carwash/app/modules/booking/views/widgets/location_option_card.dart';
import 'package:carwash/app/modules/booking/views/widgets/step_indicator.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:carwash/app/widgets/map_canvas.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class PickLocationView extends GetView<BookingLocationController> {
  const PickLocationView({super.key});

  BookingController get _bookingController => controller.bookingController;

  /// Builds the delivery location selection screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isCompactHeight = constraints.maxHeight < 760.h;
            final double mapHeight = isCompactHeight ? 220 : 360;
            return Column(
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.all(AppDimensions.spacing12.w),
                  child: Obx(
                    () => MapCanvas(
                      height: mapHeight,
                      controller: controller.mapController,
                      initialCenter: controller.mapCenter.value,
                      currentPoint: controller.currentPoint,
                      selectedPoint: controller.selectedPoint.value,
                      radiusCenter: controller.selectedPoint.value,
                      stationPoints: controller.stationPoints,
                      routePoints: controller.routePoints,
                      onMapTap: controller.selectMapPoint,
                      initialZoom: 15,
                    ),
                  ),
                ),
                Expanded(child: _buildSheet(context, constraints.maxWidth)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSheet(BuildContext context, double maxWidth) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppDimensions.radius28.r),
          topRight: Radius.circular(AppDimensions.radius28.r),
        ),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppDimensions.spacing20.w,
          AppDimensions.spacing20.h,
          AppDimensions.spacing20.w,
          AppDimensions.spacing24.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              AppStrings.stepTwo,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: AppDimensions.spacing12.h),
            const StepIndicator(currentStep: 2),
            SizedBox(height: AppDimensions.spacing20.h),
            Text(
              AppStrings.deliveryLocation,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: AppDimensions.spacing12.h),
            Text(
              LocationStrings.mapHint,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            SizedBox(height: AppDimensions.spacing12.h),
            _buildSearchField(context),
            SizedBox(height: AppDimensions.spacing16.h),
            _buildLocationOptions(maxWidth - (AppDimensions.spacing20.w * 2)),
            SizedBox(height: AppDimensions.spacing16.h),
            CurrentLocationStatusCard(controller: controller),
            SizedBox(height: AppDimensions.spacing16.h),
            AppButton(
              label: AppStrings.confirmLocation,
              onTap: _bookingController.continueFromLocation,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return Container(
      height: AppDimensions.buttonHeight.h,
      padding: EdgeInsets.symmetric(horizontal: AppDimensions.spacing16.w),
      decoration: BoxDecoration(
        color: AppColors.backgroundSoft,
        borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
      ),
      child: Obx(
        () => Row(
          children: <Widget>[
            controller.isGeocoding.value
                ? SizedBox(
                    width: 15.w,
                    height: 15.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  )
                : const Icon(Icons.search_rounded, color: AppColors.textMuted),
            SizedBox(width: AppDimensions.spacing12.w),
            Expanded(
              child: TextField(
                controller: controller.searchController,
                decoration: InputDecoration(
                  hintText: AppStrings.addressSearch,
                  border: InputBorder.none,
                  hintStyle: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                ),
                style: Theme.of(context).textTheme.bodyMedium,
                onSubmitted: controller.searchAddress,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationOptions(double maxWidth) {
    return Obx(() {
      final double spacing = AppDimensions.spacing12.w;
      final bool useSingleColumn =
          maxWidth < 360 || _bookingController.locations.length < 2;
      final double itemWidth = useSingleColumn
          ? maxWidth
          : (maxWidth - spacing) / 4;
      return Wrap(
        spacing: spacing,
        runSpacing: AppDimensions.spacing12.h,
        children: _bookingController.locations.map((LocationModel location) {
          return SizedBox(
            width: itemWidth,
            child: LocationOptionCard(
              location: location,
              onTap: () => controller.selectLocationOption(location),
            ),
          );
        }).toList(),
      );
    });
  }
}
