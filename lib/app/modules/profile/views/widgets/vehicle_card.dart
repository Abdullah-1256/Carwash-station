import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/data/models/vehicle_model.dart';
import 'package:carwash/app/widgets/app_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class VehicleCard extends StatelessWidget {
  const VehicleCard({required this.vehicle, super.key});

  final VehicleModel vehicle;

  /// Builds a vehicle summary card.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppDimensions.spacing16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 72.w,
            height: 52.h,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
            ),
            alignment: Alignment.center,
            child: Text(
              _vehicleSymbol(vehicle.iconKey),
              style: Theme.of(context).textTheme.headlineMedium,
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
                        backgroundColor: AppColors.primaryLight,
                        foregroundColor: AppColors.primary,
                      ),
                  ],
                ),
                SizedBox(height: AppDimensions.spacing4.h),
                Text(
                  '${vehicle.plate} · ${vehicle.color}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _vehicleSymbol(String key) {
    switch (key) {
      case 'suv':
        return '🚙';
      case 'coupe':
        return '🚗';
      default:
        return '🚘';
    }
  }
}
