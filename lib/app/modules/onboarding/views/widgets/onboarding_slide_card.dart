import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OnboardingSlideCard extends StatelessWidget {
  const OnboardingSlideCard({
    required this.title,
    required this.body,
    required this.buttonLabel,
    required this.isDark,
    required this.onTap,
    required this.activeIndex,
    super.key,
  });

  final String title;
  final String body;
  final String buttonLabel;
  final bool isDark;
  final VoidCallback onTap;
  final int activeIndex;

  /// Builds the lower CTA card for onboarding.
  @override
  Widget build(BuildContext context) {
    final Color textColor = isDark ? AppColors.surface : AppColors.textPrimary;
    final Color bodyColor = isDark
        ? AppColors.surface.withValues(alpha: 0.76)
        : AppColors.textSecondary;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppDimensions.spacing24.w,
        AppDimensions.spacing24.h,
        AppDimensions.spacing24.w,
        AppDimensions.spacing24.h,
      ),
      decoration: BoxDecoration(
        color: isDark ? Colors.transparent : AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppDimensions.radius24.r),
          topRight: Radius.circular(AppDimensions.radius24.r),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: textColor),
          ),
          SizedBox(height: AppDimensions.spacing8.h),
          Text(
            body,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: bodyColor),
          ),
          SizedBox(height: AppDimensions.spacing16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List<Widget>.generate(
              4,
              (int index) => Container(
                width: index == activeIndex ? 20.w : 6.w,
                height: 6.h,
                margin: EdgeInsets.symmetric(horizontal: 3.w),
                decoration: BoxDecoration(
                  color: index == activeIndex
                      ? (isDark ? AppColors.surface : AppColors.primary)
                      : (isDark
                            ? AppColors.surface.withValues(alpha: 0.28)
                            : AppColors.primaryLight),
                  borderRadius: BorderRadius.circular(AppDimensions.radius24.r),
                ),
              ),
            ),
          ),
          SizedBox(height: AppDimensions.spacing16.h),
          AppButton(
            label: buttonLabel,
            variant: isDark ? ButtonVariant.secondary : ButtonVariant.primary,
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}
