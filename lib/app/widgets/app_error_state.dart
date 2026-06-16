import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppErrorState extends StatelessWidget {
  const AppErrorState({required this.message, super.key, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  /// Builds the error state shown when loading fails.
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppDimensions.spacing24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.error_outline_rounded,
              color: AppColors.danger,
              size: AppDimensions.icon48.sp,
            ),
            SizedBox(height: AppDimensions.spacing16.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            SizedBox(height: AppDimensions.spacing20.h),
            AppButton(label: AppStrings.retry, onTap: onRetry),
          ],
        ),
      ),
    );
  }
}
