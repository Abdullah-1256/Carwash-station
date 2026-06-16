import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/data/models/vehicle_model.dart';
import 'package:carwash/app/widgets/app_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BookingVehicleCard extends StatelessWidget {
  const BookingVehicleCard({
    required this.vehicle,
    required this.isSelected,
    super.key,
    this.onTap,
  });

  final VehicleModel vehicle;
  final bool isSelected;
  final VoidCallback? onTap;

  /// Builds a saved-vehicle card for booking selection and review.
  @override
  Widget build(BuildContext context) {
    final Widget content = Container(
      padding: EdgeInsets.all(AppDimensions.spacing16.w),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryLight : AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.divider,
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: AppDimensions.spacing56.w,
            height: AppDimensions.spacing56.w,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
            ),
            child: Icon(
              Icons.directions_car_rounded,
              color: AppColors.primary,
              size: AppDimensions.icon24.sp,
            ),
          ),
          SizedBox(width: AppDimensions.spacing12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        vehicle.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (vehicle.isPrimary)
                      const AppBadge(
                        label: AppStrings.defaultPlate,
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.primary,
                      ),
                  ],
                ),
                SizedBox(height: AppDimensions.spacing4.h),
                Text(_subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          SizedBox(width: AppDimensions.spacing8.w),
          Icon(
            isSelected
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            color: isSelected ? AppColors.primary : AppColors.textMuted,
            size: AppDimensions.icon24.sp,
          ),
        ],
      ),
    );
    if (onTap == null) {
      return content;
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
        child: content,
      ),
    );
  }

  String get _subtitle {
    final String plate = vehicle.plate.trim();
    final String color = vehicle.color.trim();
    if (plate.isEmpty) {
      return color;
    }
    if (color.isEmpty) {
      return plate;
    }
    return '$plate • $color';
  }
}
