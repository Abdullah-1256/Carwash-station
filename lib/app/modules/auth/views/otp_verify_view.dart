import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/modules/auth/controllers/otp_controller.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:carwash/app/widgets/brand_mark.dart';
import 'package:carwash/app/widgets/responsive_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class OtpVerifyView extends GetView<OtpController> {
  const OtpVerifyView({super.key});

  @override
  String? get tag => AppRoutes.otpEmail;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(color: AppColors.backgroundSoft),
        child: SafeArea(
          child: ResponsiveBuilder(
            mobile: _buildMobileLayout(context),
            tablet: _buildTabletLayout(context),
            desktop: _buildDesktopLayout(context),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return SingleChildScrollView(
      padding: context.responsivePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildHeader(),
          SizedBox(height: AppDimensions.spacing24.h),
          Text('Verify OTP', style: Theme.of(context).textTheme.headlineMedium),
          SizedBox(height: AppDimensions.spacing8.h),
          Text(
            'Enter the 6-digit code sent to ${controller.verificationEmail}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: AppDimensions.spacing24.h),
          _buildOtpFields(context),
          SizedBox(height: AppDimensions.spacing20.h),
          Obx(
            () => AppButton(
              label: 'Verify OTP',
              isLoading: controller.isLoading.value,
              onTap: controller.verifyOtp,
            ),
          ),
          SizedBox(height: AppDimensions.spacing16.h),
          Obx(
            () => Center(
              child: controller.canResendOtp.value
                  ? GestureDetector(
                      onTap: controller.resendOtp,
                      child: Text(
                        'Resend OTP',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  : Text(
                      'Resend in ${controller.resendCountdown.value}s',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
            ),
          ),
          SizedBox(height: AppDimensions.spacing20.h),
          Center(
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Text(
                'Back',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabletLayout(BuildContext context) {
    return SingleChildScrollView(
      padding: context.responsivePadding,
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildHeader(),
            SizedBox(
              height: context.responsiveSpacing(AppDimensions.spacing32),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Verify OTP',
                      style: Theme.of(context).textTheme.headlineLarge,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: AppDimensions.spacing12.h),
                    Text(
                      'Enter the 6-digit code sent to ${controller.verificationEmail}',
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: context.responsiveSpacing(
                        AppDimensions.spacing32,
                      ),
                    ),
                    _buildOtpFields(context),
                    SizedBox(
                      height: context.responsiveSpacing(
                        AppDimensions.spacing24,
                      ),
                    ),
                    Obx(
                      () => AppButton(
                        label: 'Verify OTP',
                        isLoading: controller.isLoading.value,
                        onTap: controller.verifyOtp,
                      ),
                    ),
                    SizedBox(height: AppDimensions.spacing16.h),
                    Obx(
                      () => Center(
                        child: controller.canResendOtp.value
                            ? GestureDetector(
                                onTap: controller.resendOtp,
                                child: Text(
                                  'Resend OTP',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              )
                            : Text(
                                'Resend in ${controller.resendCountdown.value}s',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: AppColors.textMuted),
                              ),
                      ),
                    ),
                    SizedBox(
                      height: context.responsiveSpacing(
                        AppDimensions.spacing24,
                      ),
                    ),
                    Center(
                      child: GestureDetector(
                        onTap: () => Get.back(),
                        child: Text(
                          'Back',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          flex: 2,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: AppColors.brandGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: ResponsiveContainer(
                maxWidth: 500,
                padding: const EdgeInsets.all(64),
                child: _buildHeader(),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(64),
            child: ResponsiveContainer(
              maxWidth: 400,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    'Verify OTP',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  SizedBox(height: AppDimensions.spacing16.h),
                  Text(
                    'Enter the 6-digit code sent to ${controller.verificationEmail}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  SizedBox(height: AppDimensions.spacing48.h),
                  _buildOtpFields(context),
                  SizedBox(height: AppDimensions.spacing32.h),
                  Obx(
                    () => AppButton(
                      label: 'Verify OTP',
                      isLoading: controller.isLoading.value,
                      onTap: controller.verifyOtp,
                    ),
                  ),
                  SizedBox(height: AppDimensions.spacing16.h),
                  Obx(
                    () => Center(
                      child: controller.canResendOtp.value
                          ? GestureDetector(
                              onTap: controller.resendOtp,
                              child: Text(
                                'Resend OTP',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            )
                          : Text(
                              'Resend in ${controller.resendCountdown.value}s',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.textMuted),
                            ),
                    ),
                  ),
                  SizedBox(height: AppDimensions.spacing32.h),
                  Center(
                    child: GestureDetector(
                      onTap: () => Get.back(),
                      child: Text(
                        'Back',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpFields(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        6,
        (index) => SizedBox(
          width: 50.w,
          height: 50.h,
          child: TextFormField(
            controller: controller.otpControllers[index],
            focusNode: controller.otpFocusNodes[index],
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              LengthLimitingTextInputFormatter(1),
              FilteringTextInputFormatter.digitsOnly,
            ],
            style: Theme.of(context).textTheme.headlineSmall,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radius8.r),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radius8.r),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radius8.r),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
            onChanged: (value) {
              if (value.isNotEmpty && index < 5) {
                FocusScope.of(context).nextFocus();
              } else if (value.isEmpty && index > 0) {
                FocusScope.of(context).previousFocus();
              }
              if (controller.otp.length == 6) {
                controller.verifyOtp();
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 178.h,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.brandGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radius28.r),
      ),
      padding: EdgeInsets.all(AppDimensions.spacing24.w),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            right: -14.w,
            child: Container(
              width: 160.w,
              height: 88.h,
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.14),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(AppDimensions.radius32.r),
                  bottomRight: Radius.circular(AppDimensions.radius32.r),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Row(
              children: <Widget>[
                const BrandMark(size: AppDimensions.spacing64),
                SizedBox(width: AppDimensions.spacing16.w),
                Expanded(
                  child: Text(
                    AppStrings.appName,
                    style: Theme.of(Get.context!).textTheme.headlineMedium
                        ?.copyWith(
                          color: AppColors.surface,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
