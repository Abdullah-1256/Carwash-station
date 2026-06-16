import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StepIndicator extends StatelessWidget {
  const StepIndicator({required this.currentStep, super.key});

  final int currentStep;

  /// Builds the four-step booking flow indicator.
  @override
  Widget build(BuildContext context) {
    return Row(
      children: List<Widget>.generate(
        4,
        (int index) => Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(
              right: index == 3 ? 0 : AppDimensions.spacing8.w,
            ),
            decoration: BoxDecoration(
              color: index < currentStep
                  ? AppColors.primary
                  : AppColors.divider,
              borderRadius: BorderRadius.circular(AppDimensions.radius24.r),
            ),
          ),
        ),
      ),
    );
  }
}
