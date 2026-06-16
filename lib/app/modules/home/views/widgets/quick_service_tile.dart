import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/service_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuickServiceTile extends StatelessWidget {
  const QuickServiceTile({
    required this.service,
    required this.onTap,
    super.key,
  });

  final ServiceModel service;
  final VoidCallback onTap;

  /// Builds the quick service action tile.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppDimensions.spacing8.w,
          vertical: AppDimensions.spacing12.h,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
        ),
        child: Column(
          children: <Widget>[
            Container(
              width: 42.w,
              height: 42.w,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
              ),
              child: Icon(
                _iconFor(service.iconKey),
                color: AppColors.primary,
                size: AppDimensions.icon20.sp,
              ),
            ),
            SizedBox(height: AppDimensions.spacing8.h),
            Text(
              service.name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: AppDimensions.spacing4.h),
            Text(
              Helpers.formatCurrency(service.price),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(String key) {
    switch (key) {
      case 'spray':
        return Icons.cleaning_services_rounded;
      case 'seat':
        return Icons.chair_rounded;
      case 'shine':
        return Icons.auto_awesome_rounded;
      default:
        return Icons.local_car_wash_rounded;
    }
  }
}
