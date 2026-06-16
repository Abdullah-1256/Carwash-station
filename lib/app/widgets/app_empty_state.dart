import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    required this.title,
    required this.subtitle,
    super.key,
    this.buttonLabel,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String? buttonLabel;
  final VoidCallback? onTap;

  /// Builds the empty state shown when there is no content.
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppDimensions.spacing24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.inbox_rounded,
              color: AppColors.textMuted,
              size: AppDimensions.icon48.sp,
            ),
            SizedBox(height: AppDimensions.spacing16.h),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: AppDimensions.spacing8.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (buttonLabel != null && onTap != null) ...<Widget>[
              SizedBox(height: AppDimensions.spacing20.h),
              AppButton(label: buttonLabel!, onTap: onTap),
            ],
          ],
        ),
      ),
    );
  }
}
