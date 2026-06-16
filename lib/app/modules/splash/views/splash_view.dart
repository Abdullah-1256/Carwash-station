import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/modules/splash/controllers/splash_controller.dart';
import 'package:carwash/app/widgets/brand_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  /// Builds the branded splash experience with centered green background.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary, // Solid green background
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const BrandMark(size: AppDimensions.spacing120), // Larger centered icon
              SizedBox(height: AppDimensions.spacing24.h),
              Text(
                AppStrings.appName,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: AppColors.surface,
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppDimensions.spacing12.h),
              Text(
                AppStrings.splashTagline,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.surface.withValues(alpha: 0.8),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
