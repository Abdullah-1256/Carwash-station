import 'package:carwash/app/core/constants/admin_strings.dart';
import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/data/models/admin_user_summary_model.dart';
import 'package:carwash/app/widgets/app_avatar.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdminUserCard extends StatelessWidget {
  const AdminUserCard({
    required this.user,
    required this.joinedLabel,
    required this.onTap,
    super.key,
  });

  final AdminUserSummaryModel user;
  final String joinedLabel;
  final VoidCallback onTap;

  /// Builds a user management card for the admin users screen.
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
        child: Container(
          padding: EdgeInsets.all(AppDimensions.spacing16.w),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  AppAvatar(
                    name: user.name,
                    imageUrl: user.avatarUrl,
                    size: AppDimensions.spacing40,
                  ),
                  SizedBox(width: AppDimensions.spacing12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          user.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        SizedBox(height: AppDimensions.spacing4.h),
                        Text(
                          user.email,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing12.h),
              Text(
                '${AdminStrings.totalBookingsLabel}: ${user.totalBookings}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              SizedBox(height: AppDimensions.spacing6.h),
              Text(
                '${AdminStrings.joined}: $joinedLabel',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (user.phone.trim().isNotEmpty) ...<Widget>[
                SizedBox(height: AppDimensions.spacing6.h),
                Text(user.phone, style: Theme.of(context).textTheme.bodyMedium),
              ],
              SizedBox(height: AppDimensions.spacing16.h),
              AppButton(
                label: AppStrings.viewDetails,
                isExpanded: false,
                variant: ButtonVariant.secondary,
                onTap: onTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
