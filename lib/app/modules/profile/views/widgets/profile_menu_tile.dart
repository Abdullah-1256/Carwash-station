import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProfileMenuTile extends StatelessWidget {
  const ProfileMenuTile({
    required this.title,
    required this.icon,
    super.key,
    this.onTap,
    this.isDanger = false,
  });

  final String title;
  final IconData icon;
  final VoidCallback? onTap;
  final bool isDanger;

  /// Builds a profile settings row.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppDimensions.spacing14.h),
        child: Row(
          children: <Widget>[
            Icon(
              icon,
              color: isDanger ? AppColors.danger : AppColors.primary,
              size: AppDimensions.icon18.sp,
            ),
            SizedBox(width: AppDimensions.spacing12.w),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: isDanger ? AppColors.danger : AppColors.textPrimary,
                ),
              ),
            ),
            if (!isDanger)
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
          ],
        ),
      ),
    );
  }
}
