import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppMetricCard extends StatelessWidget {
  const AppMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    super.key,
    this.subtitle,
    this.backgroundColor = AppColors.surface,
    this.foregroundColor = AppColors.textPrimary,
    this.iconBackgroundColor = AppColors.primaryLight,
    this.borderColor,
    this.minHeight,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? subtitle;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color iconBackgroundColor;
  final Color? borderColor;
  final double? minHeight;

  /// Builds a consistent metrics card used across dashboard surfaces.
  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        minHeight: minHeight ?? AppDimensions.spacing96.h,
      ),
      padding: EdgeInsets.all(AppDimensions.spacing16.w),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
        border: Border.all(color: borderColor ?? Colors.transparent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: AppDimensions.spacing40.w,
                height: AppDimensions.spacing40.w,
                decoration: BoxDecoration(
                  color: iconBackgroundColor,
                  borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
                ),
                child: Icon(
                  icon,
                  color: foregroundColor,
                  size: AppDimensions.icon20.sp,
                ),
              ),
              SizedBox(height: AppDimensions.spacing14.h),
               Text(
                 label,
                 maxLines: 1,
                 overflow: TextOverflow.ellipsis,
                 style: Theme.of(context).textTheme.bodySmall?.copyWith(
                   color: foregroundColor.withValues(alpha: 0.74),
                   fontWeight: FontWeight.w600,
                 ),
               ),
              SizedBox(height: AppDimensions.spacing6.h),
               Text(
                 value,
                 maxLines: 1,
                 overflow: TextOverflow.ellipsis,
                 style: Theme.of(
                   context,
                 ).textTheme.titleLarge?.copyWith(color: foregroundColor),
               ),
            ],
          ),
          if (subtitle != null && subtitle!.trim().isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: AppDimensions.spacing10.h),
              child: Text(
                subtitle!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: foregroundColor.withValues(alpha: 0.64),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
