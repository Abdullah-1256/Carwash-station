import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/modules/booking/controllers/booking_controller.dart';
import 'package:carwash/app/modules/booking/views/widgets/booking_vehicle_card.dart';
import 'package:carwash/app/modules/booking/views/widgets/schedule_chip.dart';
import 'package:carwash/app/modules/booking/views/widgets/step_indicator.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:carwash/app/widgets/app_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ScheduleView extends GetView<BookingController> {
  const ScheduleView({super.key});

  /// Builds the date and schedule picker screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.all(AppDimensions.spacing20.w),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _header(context),
                    SizedBox(height: AppDimensions.spacing16.h),
                    const StepIndicator(currentStep: 3),
                    SizedBox(height: AppDimensions.spacing24.h),
                    _buildDateSelector(),
                    SizedBox(height: AppDimensions.spacing24.h),
                    Text(
                      AppStrings.available,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: AppDimensions.spacing12.h),
                    _buildTimeSlots(context),
                    SizedBox(height: AppDimensions.spacing24.h),
                    Text(
                      AppStrings.selectSavedVehicle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: AppDimensions.spacing12.h),
                    _buildVehicleSelection(),
                    SizedBox(height: AppDimensions.spacing32.h),
                    AppButton(
                      label: AppStrings.continueText,
                      onTap: controller.continueFromSchedule,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDateSelector() {
    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List<Widget>.generate(controller.scheduleDates.length, (
            int index,
          ) {
            final DateTime date = controller.scheduleDates[index];
            return Padding(
              padding: EdgeInsets.only(
                right: index == controller.scheduleDates.length - 1
                    ? 0
                    : AppDimensions.spacing12.w,
              ),
              child: ScheduleChip(
                title: DateFormat('EEE').format(date),
                subtitle: DateFormat('d').format(date),
                isActive: DateUtils.isSameDay(
                  date,
                  controller.selectedDate.value,
                ),
                onTap: () => controller.selectDate(date),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildTimeSlots(BuildContext context) {
    return Obx(() {
      if (controller.visibleTimeSlots.isEmpty) {
        return const AppEmptyState(
          title: AppStrings.unavailable,
          subtitle: AppStrings.chooseDateTime,
        );
      }
      return Wrap(
        spacing: AppDimensions.spacing10.w,
        runSpacing: AppDimensions.spacing10.h,
        children: controller.visibleTimeSlots
            .map(
              (slot) => InkWell(
                onTap: slot.isAvailable
                    ? () => controller.selectTimeSlot(slot.id)
                    : null,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacing12.w,
                    vertical: AppDimensions.spacing10.h,
                  ),
                  decoration: BoxDecoration(
                    color: slot.isSelected
                        ? AppColors.primary
                        : slot.isAvailable
                        ? AppColors.surface
                        : AppColors.divider,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radius12.r,
                    ),
                  ),
                  child: Text(
                    slot.label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: slot.isSelected
                          ? AppColors.surface
                          : slot.isAvailable
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      );
    });
  }

  Widget _buildVehicleSelection() {
    return Obx(() {
      if (controller.vehicles.isEmpty) {
        return AppEmptyState(
          title: AppStrings.noSavedVehicles,
          subtitle: AppStrings.savedVehicleBookingHint,
          buttonLabel: AppStrings.addVehicle,
          onTap: controller.openVehicles,
        );
      }
      return Column(
        children: controller.vehicles.map((vehicle) {
          return Padding(
            padding: EdgeInsets.only(bottom: AppDimensions.spacing12.h),
            child: BookingVehicleCard(
              vehicle: vehicle,
              isSelected: controller.selectedVehicleId.value == vehicle.id,
              onTap: () => controller.selectVehicle(vehicle.id),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _header(BuildContext context) {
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
        Text(
          AppStrings.schedule,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ],
    );
  }
}
