import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/modules/profile/controllers/profile_controller.dart';
import 'package:carwash/app/modules/profile/views/widgets/vehicle_card.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:carwash/app/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class VehiclesView extends GetView<ProfileController> {
  const VehiclesView({super.key});

  /// Builds the vehicle management screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.bottomSheet<void>(_addVehicleSheet(context)),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: AppColors.surface),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppDimensions.spacing20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  InkWell(
                    onTap: () => Get.back<void>(),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radius16.r,
                    ),
                    child: Container(
                      width: 42.w,
                      height: 42.w,
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                      ),
                    ),
                  ),
                  SizedBox(width: AppDimensions.spacing16.w),
                  Text(
                    AppStrings.myVehicles,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing20.h),
              Expanded(
                child: Obx(
                  () => ListView.separated(
                    itemCount: controller.vehicles.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(height: AppDimensions.spacing12.h),
                    itemBuilder: (BuildContext context, int index) {
                      return VehicleCard(vehicle: controller.vehicles[index]);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _addVehicleSheet(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppDimensions.spacing20.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppDimensions.radius28.r),
          topRight: Radius.circular(AppDimensions.radius28.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              AppStrings.addVehicle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: AppDimensions.spacing16.h),
            AppTextField(
              hintText: AppStrings.primaryVehicle,
              controller: controller.vehicleNameController,
            ),
            SizedBox(height: AppDimensions.spacing12.h),
            AppTextField(
              hintText: AppStrings.defaultPlate,
              controller: controller.vehiclePlateController,
            ),
            SizedBox(height: AppDimensions.spacing20.h),
            AppButton(
              label: AppStrings.continueText,
              onTap: () async {
                await controller.addVehicle();
                Get.back<void>();
              },
            ),
          ],
        ),
      ),
    );
  }
}
