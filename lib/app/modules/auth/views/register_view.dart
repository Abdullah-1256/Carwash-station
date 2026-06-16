import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/modules/auth/controllers/auth_controller.dart';

import 'package:carwash/app/widgets/app_button.dart';
import 'package:carwash/app/widgets/app_text_field.dart';
import 'package:carwash/app/widgets/brand_mark.dart';
import 'package:carwash/app/widgets/responsive_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class RegisterView extends GetView<AuthController> {
  const RegisterView({super.key});

  @override
  String? get tag => AppRoutes.register;

  /// Builds the register screen.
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
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildHeader(),
            SizedBox(height: AppDimensions.spacing24.h),
            Text(
              AppStrings.registerTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SizedBox(height: AppDimensions.spacing8.h),
            Text(
              AppStrings.registerSubtitle,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: AppDimensions.spacing24.h),
            _buildFormFields(context),
            SizedBox(height: AppDimensions.spacing20.h),
            _buildAuthButtons(context),
            SizedBox(height: AppDimensions.spacing20.h),
            _buildLoginLink(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTabletLayout(BuildContext context) {
    return SingleChildScrollView(
      padding: context.responsivePadding,
      child: ResponsiveContainer(
        child: Form(
          key: controller.formKey,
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
                        AppStrings.registerTitle,
                        style: Theme.of(context).textTheme.headlineLarge,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: AppDimensions.spacing12.h),
                      Text(
                        AppStrings.registerSubtitle,
                        style: Theme.of(context).textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(
                        height: context.responsiveSpacing(
                          AppDimensions.spacing32,
                        ),
                      ),
                      _buildFormFields(context),
                      SizedBox(
                        height: context.responsiveSpacing(
                          AppDimensions.spacing24,
                        ),
                      ),
                      _buildAuthButtons(context),
                      SizedBox(
                        height: context.responsiveSpacing(
                          AppDimensions.spacing24,
                        ),
                      ),
                      _buildLoginLink(context),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      children: <Widget>[
        // Left side - Branding/Design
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
        // Right side - Form
        Expanded(
          flex: 1,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(64),
            child: ResponsiveContainer(
              maxWidth: 400,
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      AppStrings.registerTitle,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    SizedBox(height: AppDimensions.spacing16.h),
                    Text(
                      AppStrings.registerSubtitle,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    SizedBox(height: AppDimensions.spacing48.h),
                    _buildFormFields(context),
                    SizedBox(height: AppDimensions.spacing32.h),
                    _buildAuthButtons(context),
                    SizedBox(height: AppDimensions.spacing32.h),
                    _buildLoginLink(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormFields(BuildContext context) {
    return Column(
      children: <Widget>[
        AppTextField(
          key: const ValueKey('registerNameField'),
          hintText: AppStrings.fullName,
          controller: controller.nameController,
          focusNode: controller.nameFocusNode,
          prefixIcon: Icons.person_outline_rounded,
          keyboardType: TextInputType.name,
          validator: controller.nameValidator,
        ),
        SizedBox(height: AppDimensions.spacing16.h),
        AppTextField(
          key: const ValueKey('registerEmailField'),
          hintText: AppStrings.email,
          controller: controller.emailController,
          focusNode: controller.emailFocusNode,
          prefixIcon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
          validator: controller.emailValidator,
        ),
        SizedBox(height: AppDimensions.spacing16.h),
        Obx(
          () => AppTextField(
            key: const ValueKey('registerPasswordField'),
            hintText: AppStrings.password,
            controller: controller.passwordController,
            focusNode: controller.passwordFocusNode,
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: controller.obscurePassword.value,
            validator: controller.passwordValidator,
            suffixIcon: IconButton(
              onPressed: controller.togglePassword,
              icon: Icon(
                controller.obscurePassword.value
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ),
        SizedBox(height: AppDimensions.spacing16.h),
        Obx(
          () => AppTextField(
            hintText: AppStrings.confirmPassword,
            controller: controller.confirmPasswordController,
            focusNode: controller.confirmPasswordFocusNode,
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: controller.obscurePassword.value,
            validator: controller.confirmPasswordValidator,
            suffixIcon: IconButton(
              onPressed: controller.togglePassword,
              icon: Icon(
                controller.obscurePassword.value
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAuthButtons(BuildContext context) {
    return Obx(
      () => AppButton(
        label: AppStrings.register,
        isLoading: controller.isLoading.value,
        onTap: controller.register,
      ),
    );
  }

  Widget _buildLoginLink(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: () => Get.offNamed(AppRoutes.login),
        child: RichText(
          text: TextSpan(
            style: Theme.of(context).textTheme.bodyMedium,
            children: <InlineSpan>[
              const TextSpan(text: AppStrings.haveAccount),
              TextSpan(
                text: ' ${AppStrings.login}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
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
