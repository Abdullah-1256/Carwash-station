import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/data/models/service_station_model.dart';
import 'package:carwash/app/widgets/app_badge.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExploreStationCard extends StatelessWidget {
  const ExploreStationCard({
    required this.station,
    required this.isSelected,
    required this.onTap,
    required this.onBook,
    super.key,
  });

  final ServiceStationModel station;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onBook;

  /// Builds a selectable service-station card for the explore list.
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
        child: Container(
          padding: EdgeInsets.all(AppDimensions.spacing16.w),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryLight : AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.divider,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: AppDimensions.spacing48.w,
                    height: AppDimensions.spacing48.w,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radius16.r,
                      ),
                    ),
                    child: Icon(
                      Icons.local_car_wash_rounded,
                      color: AppColors.primary,
                      size: AppDimensions.icon24.sp,
                    ),
                  ),
                  SizedBox(width: AppDimensions.spacing12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          station.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        SizedBox(height: AppDimensions.spacing4.h),
                        Text(
                          station.address,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing12.h),
              Wrap(
                spacing: AppDimensions.spacing8.w,
                runSpacing: AppDimensions.spacing8.h,
                children: <Widget>[
                  AppBadge(label: station.distanceLabel),
                  AppBadge(
                    label: station.categoryLabel,
                    backgroundColor: AppColors.primaryLight,
                    foregroundColor: AppColors.primary,
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing16.h),
              AppButton(
                label: AppStrings.bookNow,
                icon: Icons.arrow_forward_rounded,
                isExpanded: false,
                onTap: onBook,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
