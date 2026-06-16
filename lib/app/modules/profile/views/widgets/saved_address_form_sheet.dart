import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/profile_strings.dart';
import 'package:carwash/app/core/utils/validators.dart';
import 'package:carwash/app/modules/profile/controllers/profile_controller.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:carwash/app/widgets/app_loader.dart';
import 'package:carwash/app/widgets/app_text_field.dart';
import 'package:carwash/app/widgets/map_canvas.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class SavedAddressFormSheet extends StatelessWidget {
  const SavedAddressFormSheet({
    required this.controller,
    required this.title,
    super.key,
  });

  final ProfileController controller;
  final String title;

  /// Builds the add and edit address form sheet.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: EdgeInsets.all(AppDimensions.spacing20.w),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radius28.r),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Form(
            key: controller.addressFormKey,
            child: Obx(() {
              if (controller.isLoading.value) {
                return const SizedBox(height: 260, child: AppLoader());
              }
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    SizedBox(height: AppDimensions.spacing16.h),
                    Text(
                      ProfileStrings.tapMapToPin,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    SizedBox(height: AppDimensions.spacing12.h),
                    _buildSearchField(context),
                    SizedBox(height: AppDimensions.spacing12.h),
                    MapCanvas(
                      height: 220,
                      controller: controller.addressMapController,
                      onMapTap: controller.selectAddressMapPoint,
                    ),
                    SizedBox(height: AppDimensions.spacing16.h),
                    AppTextField(
                      hintText: ProfileStrings.addressLabel,
                      controller: controller.addressLabelController,
                      validator: Validators.requiredField,
                    ),
                    SizedBox(height: AppDimensions.spacing12.h),
                    AppTextField(
                      hintText: ProfileStrings.addressLine,
                      controller: controller.addressLineController,
                      validator: Validators.requiredField,
                    ),
                    SizedBox(height: AppDimensions.spacing12.h),
                    AppTextField(
                      hintText: ProfileStrings.city,
                      controller: controller.cityController,
                      validator: Validators.requiredField,
                    ),
                    SizedBox(height: AppDimensions.spacing12.h),
                    AppTextField(
                      hintText: ProfileStrings.state,
                      controller: controller.stateController,
                      validator: Validators.requiredField,
                    ),
                    SizedBox(height: AppDimensions.spacing12.h),
                    AppTextField(
                      hintText: ProfileStrings.postalCode,
                      controller: controller.postalCodeController,
                      validator: Validators.requiredField,
                      keyboardType: TextInputType.number,
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: controller.isAddressDefault.value,
                      title: const Text(ProfileStrings.setDefaultAddress),
                      onChanged: (bool value) {
                        controller.isAddressDefault.value = value;
                      },
                    ),
                    SizedBox(height: AppDimensions.spacing12.h),
                    AppButton(
                      label: ProfileStrings.saveChanges,
                      isLoading: controller.isSavingAddress.value,
                      onTap: () async {
                        final String? successMessage = await controller
                            .saveAddress();
                        if (successMessage != null && context.mounted) {
                          Get.back<void>();
                          await controller.refreshProfileSection(
                            successMessage: successMessage,
                          );
                        }
                      },
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return Container(
      height: AppDimensions.buttonHeight.h,
      padding: EdgeInsets.symmetric(horizontal: AppDimensions.spacing16.w),
      decoration: BoxDecoration(
        color: AppColors.backgroundSoft,
        borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
      ),
      child: Obx(() {
        return Row(
          children: <Widget>[
            controller.isAddressGeocoding.value
                ? SizedBox(
                    width: 20.w,
                    height: 20.w,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.search_rounded, color: AppColors.textMuted),
            SizedBox(width: AppDimensions.spacing12.w),
            Expanded(
              child: TextField(
                controller: controller.addressSearchController,
                decoration: const InputDecoration(
                  hintText: ProfileStrings.searchMapAddress,
                  border: InputBorder.none,
                ),
                onSubmitted: controller.searchAddressLocation,
              ),
            ),
          ],
        );
      }),
    );
  }
}
