import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ScheduleChip extends StatelessWidget {
  const ScheduleChip({
    required this.title,
    required this.subtitle,
    required this.isActive,
    required this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final bool isActive;
  final VoidCallback onTap;

  /// Builds a selectable date or time chip.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radius12.r),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppDimensions.spacing12.w,
          vertical: AppDimensions.spacing10.h,
        ),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radius12.r),
          border: Border.all(
            color: isActive ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Column(
          children: <Widget>[
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isActive ? AppColors.surface : AppColors.textSecondary,
              ),
            ),
            SizedBox(height: AppDimensions.spacing4.h),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: isActive ? AppColors.surface : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
