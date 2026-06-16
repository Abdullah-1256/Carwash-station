part of 'tracking_view.dart';

extension TrackingViewSections on TrackingView {
  Widget _buildTrackingLayout(BuildContext context, BookingModel booking) {
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: MapCanvas(
            showRoute: true,
            height: double.infinity,
            controller: controller.mapController,
            initialCenter: controller.mapCenter.value,
            currentPoint: controller.currentPoint.value,
            currentMarkerIcon: controller.isDirectionActive.value
                ? Icons.navigation_rounded
                : Icons.my_location_rounded,
            currentMarkerColor: controller.isDirectionActive.value
                ? AppColors.primary
                : AppColors.info,
            currentMarkerRotation: controller.isDirectionActive.value
                ? controller.vehicleHeadingDegrees.value
                : null,
            selectedPoint: controller.destinationPoint,
            routePoints: controller.routePoints.toList(growable: false),
            cameraFitPoints: controller.cameraFitPoints.toList(growable: false),
            cameraFitPadding: EdgeInsets.fromLTRB(
              AppDimensions.spacing24.w,
              AppDimensions.spacing96.h,
              AppDimensions.spacing24.w,
              AppDimensions.spacing120.h + AppDimensions.spacing72.h,
            ),
            cameraFitMaxZoom: controller.isDirectionActive.value ? 16.5 : 15.2,
            onMapInteraction: controller.handleMapInteraction,
          ),
        ),
        Padding(
          padding: EdgeInsets.all(AppDimensions.spacing16.w),
          child: Column(
            children: <Widget>[
              _buildTopBar(context),
              const Spacer(),
              _buildBottomCard(context, booking),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: <Widget>[
        _buildRoundAction(
          context: context,
          icon: Icons.arrow_back_ios_new_rounded,
          label: AppStrings.cancel,
          onTap: () => Get.back<void>(),
        ),
        SizedBox(width: AppDimensions.spacing12.w),
        Expanded(
          child: Wrap(
            spacing: AppDimensions.spacing8.w,
            runSpacing: AppDimensions.spacing8.h,
            children: <Widget>[
              if (controller.isLoadingRoute.value)
                const AppBadge(
                  label: AppStrings.fetchingLocation,
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.primary,
                ),
              AppBadge(
                label: controller.isDirectionActive.value
                    ? controller.isAutoFollowPaused
                          ? AppStrings.autoFollowPaused
                          : AppStrings.autoFollowOn
                    : AppStrings.routePreview,
                backgroundColor: AppColors.surface,
                foregroundColor: controller.isAutoFollowPaused
                    ? AppColors.warning
                    : AppColors.textPrimary,
              ),
            ],
          ),
        ),
        SizedBox(width: AppDimensions.spacing12.w),
        _buildRoundAction(
          context: context,
          icon: Icons.my_location_rounded,
          label: AppStrings.recenter,
          onTap: controller.resumeAutoFollow,
        ),
      ],
    );
  }
}
