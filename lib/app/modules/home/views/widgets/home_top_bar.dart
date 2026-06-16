import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/constants/location_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({
    required this.greeting,
    required this.locationLabel,
    required this.isFetchingLocation,
    required this.notificationCount,
    required this.onRefreshLocation,
    super.key,
  });

  final String greeting;
  final String locationLabel;
  final bool isFetchingLocation;
  final int notificationCount;
  final VoidCallback onRefreshLocation;

  /// Builds the home greeting, live location, and notification area.
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool stacked = constraints.maxWidth < 440;
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: _buildLocationChip(context)),
                  SizedBox(width: AppDimensions.spacing12.w),
                  _buildNotificationButton(context),
                ],
              ),
              SizedBox(height: AppDimensions.spacing12.h),
              _buildGreetingText(context),
            ],
          );
        }
        return Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _buildLocationChip(context),
                  SizedBox(height: AppDimensions.spacing8.h),
                  _buildGreetingText(context),
                ],
              ),
            ),
            SizedBox(width: AppDimensions.spacing12.w),
            _buildNotificationButton(context),
          ],
        );
      },
    );
  }

  Widget _buildLocationChip(BuildContext context) {
    final String label = isFetchingLocation
        ? AppStrings.fetchingLocation
        : locationLabel;
    final bool needsLocation = label == LocationStrings.tapToSetLocation;
    return InkWell(
      onTap: onRefreshLocation,
      borderRadius: BorderRadius.circular(AppDimensions.radius24.r),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppDimensions.spacing12.w,
          vertical: AppDimensions.spacing8.h,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radius24.r),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.location_on_rounded,
              size: AppDimensions.icon16.sp,
              color: AppColors.textPrimary,
            ),
            SizedBox(width: AppDimensions.spacing4.w),
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textPrimary),
              ),
            ),
            Icon(
              needsLocation ? Icons.my_location_rounded : Icons.refresh_rounded,
              size: AppDimensions.icon16.sp,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGreetingText(BuildContext context) {
    return Text(
      greeting,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.titleLarge,
    );
  }

  Widget _buildNotificationButton(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          width: AppDimensions.icon44.w,
          height: AppDimensions.icon44.w,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.notifications_none_rounded),
        ),
        if (notificationCount > 0)
          Positioned(
            top: -AppDimensions.spacing2.h,
            right: -AppDimensions.spacing2.w,
            child: Container(
              constraints: BoxConstraints(
                minWidth: AppDimensions.spacing18.w,
                minHeight: AppDimensions.spacing18.w,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: AppDimensions.spacing4.w,
              ),
              decoration: const BoxDecoration(
                color: AppColors.danger,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                notificationCount > 99 ? '99+' : '$notificationCount',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.surface,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
