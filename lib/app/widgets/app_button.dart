import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum ButtonVariant { primary, secondary, outline, ghost }

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    super.key,
    this.onTap,
    this.isLoading = false,
    this.variant = ButtonVariant.primary,
    this.isExpanded = true,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final bool isLoading;
  final ButtonVariant variant;
  final bool isExpanded;
  final IconData? icon;

  /// Builds a reusable button with app-wide styling variants.
  @override
  Widget build(BuildContext context) {
    final Widget child = isLoading
        ? SizedBox(
            height: AppDimensions.spacing20.h,
            width: AppDimensions.spacing20.w,
            child: const CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.surface,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: AppDimensions.icon18.sp),
                SizedBox(width: AppDimensions.spacing8.w),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    return SizedBox(
      width: isExpanded ? double.infinity : null,
      height: AppDimensions.buttonHeight.h,
      child: ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: _resolveStyle(),
        child: child,
      ),
    );
  }

  ButtonStyle _resolveStyle() {
    switch (variant) {
      case ButtonVariant.secondary:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryLight,
          foregroundColor: AppColors.primary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
          ),
        );
      case ButtonVariant.outline:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.primary,
          elevation: 0,
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
          ),
        );
      case ButtonVariant.ghost:
        return ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.primary,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
          ),
        );
      case ButtonVariant.primary:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
          ),
        );
    }
  }
}
