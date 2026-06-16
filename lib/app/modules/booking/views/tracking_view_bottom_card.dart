part of 'tracking_view.dart';

extension TrackingViewBottomCard on TrackingView {
  Widget _buildBottomCard(BuildContext context, BookingModel booking) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppDimensions.spacing20.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius24.r),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: AppDimensions.cardShadowBlur,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: Container(
              width: AppDimensions.spacing48.w,
              height: AppDimensions.spacing4.h,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(AppDimensions.radius24.r),
              ),
            ),
          ),
          SizedBox(height: AppDimensions.spacing16.h),
          Text(booking.status, style: Theme.of(context).textTheme.titleMedium),
          SizedBox(height: AppDimensions.spacing6.h),
          Text(
            controller.destinationLabel,
            style: Theme.of(context).textTheme.titleLarge,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: AppDimensions.spacing12.h),
          Wrap(
            spacing: AppDimensions.spacing8.w,
            runSpacing: AppDimensions.spacing8.h,
            children: <Widget>[
              AppBadge(
                label: booking.schedule,
                backgroundColor: AppColors.primaryLight,
                foregroundColor: AppColors.primary,
              ),
              if (controller.remainingDistanceMeters.value > 0)
                AppBadge(
                  label:
                      '${controller.distanceCountdownLabel} ${AppStrings.away}',
                  backgroundColor: AppColors.accentSoft,
                  foregroundColor: AppColors.accent,
                ),
              if (controller.remainingDurationSeconds.value > 0)
                AppBadge(
                  label: '${AppStrings.eta} ${controller.etaCountdownLabel}',
                  backgroundColor: AppColors.surfaceMuted,
                  foregroundColor: AppColors.textPrimary,
                ),
            ],
          ),
          SizedBox(height: AppDimensions.spacing14.h),
          Text(
            '${booking.vehicle.isEmpty ? AppStrings.carDetails : booking.vehicle} • '
            '${booking.paymentStatus.isEmpty ? AppStrings.paymentPending : booking.paymentStatus}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (controller.currentPoint.value == null &&
              !controller.isLoadingRoute.value) ...<Widget>[
            SizedBox(height: AppDimensions.spacing12.h),
            const AppBadge(
              label: AppStrings.locationUnavailable,
              backgroundColor: AppColors.surfaceMuted,
              foregroundColor: AppColors.warning,
            ),
          ],
          SizedBox(height: AppDimensions.spacing16.h),
          AppButton(
            label: controller.isDirectionActive.value
                ? AppStrings.stop
                : AppStrings.startDirection,
            variant: controller.isDirectionActive.value
                ? ButtonVariant.outline
                : ButtonVariant.primary,
            icon: controller.isDirectionActive.value
                ? Icons.close_rounded
                : Icons.navigation_rounded,
            isLoading: controller.isStartingDirection.value,
            onTap: controller.isDirectionActive.value
                ? controller.stopDirection
                : controller.startDirection,
          ),
        ],
      ),
    );
  }

  Widget _buildRoundAction({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppDimensions.radius24.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radius24.r),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppDimensions.spacing12.w,
            vertical: AppDimensions.spacing10.h,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: AppDimensions.icon18.sp),
              SizedBox(width: AppDimensions.spacing8.w),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
