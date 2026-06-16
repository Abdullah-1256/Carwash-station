import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/modules/auth/controllers/auth_controller.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:carwash/app/widgets/brand_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class OtpVerificationView extends GetView<AuthController> {
  const OtpVerificationView({super.key});

  @override
  String? get tag => AppRoutes.otpVerification;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(color: AppColors.backgroundSoft),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: AppDimensions.spacing24.w,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                SizedBox(height: AppDimensions.spacing48.h),
                const BrandMark(size: AppDimensions.spacing80),
                SizedBox(height: AppDimensions.spacing32.h),
                Text(
                  'Verify Your Phone',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppDimensions.spacing16.h),
                Text(
                  'Enter the 6-digit code sent to your phone',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppDimensions.spacing48.h),
                _buildOtpInput(context),
                SizedBox(height: AppDimensions.spacing32.h),
                _buildVerifyButton(context),
                SizedBox(height: AppDimensions.spacing24.h),
                _buildResendCode(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOtpInput(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        6,
        (index) => SizedBox(
          width: 50.w,
          height: 60.h,
          child: TextFormField(
            controller: controller.otpControllers[index],
            focusNode: controller.otpFocusNodes[index],
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(1),
            ],
            style: Theme.of(context).textTheme.headlineMedium,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radius12.r),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radius12.r),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radius12.r),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
            onChanged: (value) {
              if (value.isNotEmpty && index < 5) {
                controller.otpFocusNodes[index + 1].requestFocus();
              }
              controller.checkOtpComplete();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildVerifyButton(BuildContext context) {
    return Obx(
      () => AppButton(
        label: 'Verify',
        isLoading: controller.isLoading.value,
        onTap: controller.otpComplete.value ? controller.verifyOtp : null,
      ),
    );
  }

  Widget _buildResendCode(BuildContext context) {
    return Obx(
      () => TextButton(
        onPressed: controller.canResendOtp.value ? controller.resendOtp : null,
        child: Text(
          controller.canResendOtp.value
              ? 'Resend Code'
              : 'Resend in ${controller.resendCountdown.value}s',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: controller.canResendOtp.value
                ? AppColors.primary
                : AppColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
