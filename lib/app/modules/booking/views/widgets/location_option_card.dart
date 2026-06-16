import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/data/models/location_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LocationOptionCard extends StatelessWidget {
  const LocationOptionCard({
    required this.location,
    required this.onTap,
    super.key,
  });

  final LocationModel location;
  final VoidCallback onTap;

  /// Builds a location choice card.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
      child: Container(
        padding: EdgeInsets.all(AppDimensions.spacing16.w),
        decoration: BoxDecoration(
          color: location.isSelected
              ? AppColors.primaryLight
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
          border: Border.all(
            color: location.isSelected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  location.kind == 'delivery'
                      ? Icons.location_pin
                      : Icons.garage_rounded,
                  color: AppColors.primary,
                  size: AppDimensions.icon28.sp,
                ),
                const Spacer(),
                if (location.isSelected)
                  Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.primary,
                    size: AppDimensions.icon20.sp,
                  ),
              ],
            ),
            SizedBox(height: AppDimensions.spacing12.h),
            Text(
              location.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (location.subtitle.trim().isNotEmpty) ...<Widget>[
              SizedBox(height: AppDimensions.spacing6.h),
              Text(
                location.subtitle,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
