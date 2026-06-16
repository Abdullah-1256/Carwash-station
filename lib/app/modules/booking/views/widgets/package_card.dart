import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/package_model.dart';
import 'package:carwash/app/widgets/app_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PackageCard extends StatelessWidget {
  const PackageCard({
    required this.package,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final PackageModel package;
  final bool isSelected;
  final VoidCallback onTap;

  /// Builds a selectable wash package card.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
      child: Container(
        padding: EdgeInsets.all(AppDimensions.spacing14.w),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (package.isFeatured)
              const AppBadge(
                label: AppStrings.featured,
                backgroundColor: AppColors.accentSoft,
                foregroundColor: AppColors.coinDark,
              ),
            if (package.isFeatured) SizedBox(height: AppDimensions.spacing10.h),
            Text(
              package.name,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: isSelected ? AppColors.surface : AppColors.textPrimary,
              ),
            ),
            SizedBox(height: AppDimensions.spacing8.h),
            Text(
              package.description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isSelected
                    ? AppColors.surface.withValues(alpha: 0.8)
                    : AppColors.textSecondary,
              ),
            ),
            SizedBox(height: AppDimensions.spacing12.h),
            Text(
              Helpers.formatCurrency(package.price),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: isSelected ? AppColors.surface : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
