import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/modules/booking/controllers/booking_controller.dart';
import 'package:carwash/app/modules/booking/views/widgets/package_card.dart';
import 'package:carwash/app/modules/booking/views/widgets/step_indicator.dart';
import 'package:carwash/app/widgets/app_badge.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:carwash/app/widgets/app_error_state.dart';
import 'package:carwash/app/widgets/app_loader.dart';
import 'package:carwash/app/widgets/responsive_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class SelectServiceView extends GetView<BookingController> {
  const SelectServiceView({super.key});

  /// Builds the package selection screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const AppLoader();
          }
          if (controller.errorMessage.isNotEmpty) {
            return AppErrorState(
              message: controller.errorMessage.value,
              onRetry: controller.loadFlowData,
            );
          }
          return ResponsiveBuilder(
            mobile: _buildMobileLayout(context),
            tablet: _buildTabletLayout(context),
            desktop: _buildDesktopLayout(context),
          );
        }),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return SingleChildScrollView(
      padding: context.responsivePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _header(context, AppStrings.stepOne),
          SizedBox(height: AppDimensions.spacing16.h),
          const StepIndicator(currentStep: 1),
          SizedBox(height: AppDimensions.spacing24.h),
          Text(
            AppStrings.choosePackage,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          SizedBox(height: AppDimensions.spacing8.h),
          Text(
            AppStrings.packageSubtitle,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: AppDimensions.spacing20.h),
          SizedBox(
            height: 250.h,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: controller.packages
                  .map(
                    (package) => Container(
                      width: 135.w,
                      margin: EdgeInsets.only(right: AppDimensions.spacing12.w),
                      child: PackageCard(
                        package: package,
                        isSelected:
                            controller.selectedPackageId.value == package.id,
                        onTap: () => controller.selectPackage(package.id),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          SizedBox(height: AppDimensions.spacing20.h),
          Text(
            AppStrings.selectExtras,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          SizedBox(height: AppDimensions.spacing4.h),
          Text(
            AppStrings.packageSubtitle,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          SizedBox(height: AppDimensions.spacing12.h),
          Wrap(
            spacing: AppDimensions.spacing8.w,
            runSpacing: AppDimensions.spacing8.h,
            children: (controller.selectedPackage?.features ?? <String>[])
                .map(
                  (String extra) => InkWell(
                    onTap: () => controller.toggleExtra(extra),
                    child: AppBadge(
                      label: extra,
                      backgroundColor: controller.selectedExtras.contains(extra)
                          ? AppColors.primaryLight
                          : AppColors.surfaceMuted,
                      foregroundColor: controller.selectedExtras.contains(extra)
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                )
                .toList(),
          ),
          SizedBox(height: AppDimensions.spacing32.h),
          Obx(
            () => AppButton(
              label: AppStrings.next,
              isLoading: controller.isLoading.value,
              onTap: controller.continueFromPackage,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabletLayout(BuildContext context) {
    return Padding(
      padding: context.responsivePadding,
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _header(context, AppStrings.stepOne),
            SizedBox(height: AppDimensions.spacing20.h),
            const StepIndicator(currentStep: 1),
            SizedBox(
              height: context.responsiveSpacing(AppDimensions.spacing32),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      AppStrings.choosePackage,
                      style: Theme.of(context).textTheme.headlineLarge,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: AppDimensions.spacing12.h),
                    Text(
                      AppStrings.packageSubtitle,
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: context.responsiveSpacing(
                        AppDimensions.spacing32,
                      ),
                    ),
                    ResponsiveGrid(
                      mobileCrossAxisCount: 1,
                      tabletCrossAxisCount: 3,
                      desktopCrossAxisCount: 3,
                      crossAxisSpacing: AppDimensions.spacing20,
                      mainAxisSpacing: AppDimensions.spacing20,
                      childAspectRatio: 0.8,
                      children: controller.packages
                          .map(
                            (package) => PackageCard(
                              package: package,
                              isSelected:
                                  controller.selectedPackageId.value ==
                                  package.id,
                              onTap: () => controller.selectPackage(package.id),
                            ),
                          )
                          .toList(),
                    ),
                    SizedBox(
                      height: context.responsiveSpacing(
                        AppDimensions.spacing32,
                      ),
                    ),
                    Text(
                      AppStrings.selectExtras,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    SizedBox(height: AppDimensions.spacing8.h),
                    Text(
                      AppStrings.packageSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    SizedBox(height: AppDimensions.spacing16.h),
                    Wrap(
                      spacing: AppDimensions.spacing12.w,
                      runSpacing: AppDimensions.spacing12.h,
                      children:
                          (controller.selectedPackage?.features ?? <String>[])
                              .map(
                                (String extra) => InkWell(
                                  onTap: () => controller.toggleExtra(extra),
                                  child: AppBadge(
                                    label: extra,
                                    backgroundColor:
                                        controller.selectedExtras.contains(
                                          extra,
                                        )
                                        ? AppColors.primaryLight
                                        : AppColors.surfaceMuted,
                                    foregroundColor:
                                        controller.selectedExtras.contains(
                                          extra,
                                        )
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Obx(
              () => AppButton(
                label: AppStrings.next,
                isLoading: controller.isLoading.value,
                onTap: controller.continueFromPackage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: ResponsiveContainer(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _header(context, AppStrings.stepOne),
                  SizedBox(height: AppDimensions.spacing24.h),
                  const StepIndicator(currentStep: 1),
                  SizedBox(height: AppDimensions.spacing48.h),
                  Text(
                    AppStrings.choosePackage,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  SizedBox(height: AppDimensions.spacing16.h),
                  Text(
                    AppStrings.packageSubtitle,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  SizedBox(height: AppDimensions.spacing32.h),
                  ResponsiveGrid(
                    mobileCrossAxisCount: 1,
                    tabletCrossAxisCount: 1,
                    desktopCrossAxisCount: 3,
                    crossAxisSpacing: AppDimensions.spacing24,
                    mainAxisSpacing: AppDimensions.spacing24,
                    childAspectRatio: 0.8,
                    children: controller.packages
                        .map(
                          (package) => PackageCard(
                            package: package,
                            isSelected:
                                controller.selectedPackageId.value ==
                                package.id,
                            onTap: () => controller.selectPackage(package.id),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppDimensions.spacing48.w),
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(height: AppDimensions.spacing120.h),
                  Text(
                    AppStrings.selectExtras,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  SizedBox(height: AppDimensions.spacing12.h),
                  Text(
                    AppStrings.packageSubtitle,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  SizedBox(height: AppDimensions.spacing24.h),
                  Wrap(
                    spacing: AppDimensions.spacing16.w,
                    runSpacing: AppDimensions.spacing16.h,
                    children:
                        (controller.selectedPackage?.features ?? <String>[])
                            .map(
                              (String extra) => InkWell(
                                onTap: () => controller.toggleExtra(extra),
                                child: AppBadge(
                                  label: extra,
                                  backgroundColor:
                                      controller.selectedExtras.contains(extra)
                                      ? AppColors.primaryLight
                                      : AppColors.surfaceMuted,
                                  foregroundColor:
                                      controller.selectedExtras.contains(extra)
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            )
                            .toList(),
                  ),
                  const Spacer(),
                  Obx(
                    () => AppButton(
                      label: AppStrings.next,
                      isLoading: controller.isLoading.value,
                      onTap: controller.continueFromPackage,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, String step) {
    return Row(
      children: <Widget>[
        InkWell(
          onTap: () => Get.back<void>(),
          borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
          child: Container(
            width: 42.w,
            height: 42.w,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          ),
        ),
        SizedBox(width: AppDimensions.spacing16.w),
        Text(step, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
