import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = AppDimensions.spacing72});

  final double size;

  /// Builds the water-drop brand mark used across splash and auth screens.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.bannerGradient,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(size.r * 0.55),
          topRight: Radius.circular(size.r * 0.55),
          bottomLeft: Radius.circular(size.r * 0.45),
          bottomRight: Radius.circular(size.r * 0.45),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: AppDimensions.cardShadowBlur.r,
            offset: Offset(0, AppDimensions.spacing10.h),
          ),
        ],
      ),
      child: Icon(
        Icons.water_drop_rounded,
        color: AppColors.surface.withValues(alpha: 0.88),
        size: (size * 0.55).sp,
      ),
    );
  }
}
