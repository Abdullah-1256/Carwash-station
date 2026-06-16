import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/constants/profile_strings.dart';
import 'package:carwash/app/core/utils/validators.dart';
import 'package:carwash/app/modules/profile/controllers/profile_controller.dart';
import 'package:carwash/app/modules/profile/views/widgets/profile_section_scaffold.dart';
import 'package:carwash/app/widgets/app_avatar.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:carwash/app/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class EditProfileView extends GetView<ProfileController> {
  const EditProfileView({super.key});

  /// Builds the profile edit screen.
  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: ProfileStrings.editProfile,
      child: Obx(() {
        return SingleChildScrollView(
          child: Form(
            key: controller.profileFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: AppAvatar(
                    name: controller.user.value?.name ?? AppStrings.guestName,
                    imageBytes: controller.selectedAvatarBytes.value,
                    imageUrl: controller.user.value?.avatarUrl ?? '',
                    size: AppDimensions.spacing80,
                  ),
                ),
                SizedBox(height: AppDimensions.spacing12.h),
                Center(
                  child: AppButton(
                    label: ProfileStrings.choosePhoto,
                    variant: ButtonVariant.outline,
                    isExpanded: false,
                    icon: Icons.photo_library_outlined,
                    onTap: controller.pickProfileImage,
                  ),
                ),
                SizedBox(height: AppDimensions.spacing24.h),
                Text(
                  controller.user.value?.email ?? '',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                SizedBox(height: AppDimensions.spacing16.h),
                AppTextField(
                  hintText: AppStrings.fullName,
                  controller: controller.nameController,
                  prefixIcon: Icons.person_outline_rounded,
                  validator: Validators.requiredField,
                ),
                SizedBox(height: AppDimensions.spacing12.h),
                AppTextField(
                  hintText: ProfileStrings.phone,
                  controller: controller.phoneController,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                SizedBox(height: AppDimensions.spacing24.h),
                AppButton(
                  label: ProfileStrings.saveChanges,
                  isLoading: controller.isSavingProfile.value,
                  onTap: () async {
                    final bool saved = await controller.saveProfile();
                    if (saved && context.mounted) {
                      Get.back<void>();
                    }
                  },
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
