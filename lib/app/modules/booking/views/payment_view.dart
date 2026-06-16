import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/data/models/payment_method_model.dart';
import 'package:carwash/app/modules/booking/controllers/appointment_controller.dart';
import 'package:carwash/app/modules/booking/controllers/booking_controller.dart';
import 'package:carwash/app/modules/booking/views/widgets/appointment_summary_card.dart';
import 'package:carwash/app/modules/booking/views/widgets/booking_vehicle_card.dart';
import 'package:carwash/app/modules/booking/views/widgets/payment_method_tile.dart';
import 'package:carwash/app/modules/booking/views/widgets/step_indicator.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:carwash/app/widgets/app_empty_state.dart';
import 'package:carwash/app/widgets/app_text_field.dart';
import 'package:carwash/app/widgets/responsive_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class PaymentView extends GetView<AppointmentController> {
  const PaymentView({super.key});

  /// Builds the appointment details and payment screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ResponsiveBuilder(
          mobile: _buildContent(context),
          tablet: Center(child: _buildConstrainedContent(context)),
          desktop: Center(child: _buildConstrainedContent(context)),
        ),
      ),
    );
  }

  Widget _buildConstrainedContent(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: AppDimensions.maxContentWidth,
      ),
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(AppDimensions.spacing20.w),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight:
              MediaQuery.of(context).size.height -
              MediaQuery.of(context).padding.top -
              MediaQuery.of(context).padding.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _header(context),
            SizedBox(height: AppDimensions.spacing16.h),
            const StepIndicator(currentStep: 4),
            SizedBox(height: AppDimensions.spacing24.h),
            _buildVehicleSection(),
            SizedBox(height: AppDimensions.spacing20.h),
            _buildOrderSummary(),
            SizedBox(height: AppDimensions.spacing20.h),
            _buildPaymentMethods(context),
            SizedBox(height: AppDimensions.spacing8.h),
            Obx(
              () => AppButton(
                label: AppStrings.confirmAppointment,
                isLoading: controller.isSubmitting.value,
                onTap: controller.submitAppointment,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: <Widget>[
        InkWell(
          onTap: () => Get.back<void>(),
          borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
          child: Container(
            width: AppDimensions.icon42.w,
            height: AppDimensions.icon42.w,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: AppDimensions.icon18.sp,
            ),
          ),
        ),
        SizedBox(width: AppDimensions.spacing16.w),
        Text(
          AppStrings.appointmentDetails,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ],
    );
  }

  Widget _buildVehicleSection() {
    final BookingController booking = controller.bookingController;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          AppStrings.savedVehicleForBooking,
          style: Get.textTheme.titleMedium,
        ),
        SizedBox(height: AppDimensions.spacing12.h),
        Obx(() {
          final vehicle = booking.selectedVehicle;
          if (vehicle == null) {
            return AppEmptyState(
              title: AppStrings.noSavedVehicles,
              subtitle: AppStrings.savedVehicleBookingHint,
              buttonLabel: AppStrings.addVehicle,
              onTap: booking.openVehicles,
            );
          }
          return BookingVehicleCard(
            vehicle: vehicle,
            isSelected: true,
            onTap: booking.openVehicles,
          );
        }),
        SizedBox(height: AppDimensions.spacing12.h),
        AppTextField(
          hintText: AppStrings.appointmentNotes,
          controller: controller.notesController,
          prefixIcon: Icons.notes_rounded,
        ),
      ],
    );
  }

  Widget _buildOrderSummary() {
    final BookingController booking = controller.bookingController;
    final String packageName =
        booking.selectedPackage?.name ?? AppStrings.standard;
    final num packagePrice = booking.selectedPackage?.price ?? 0;
    return AppointmentSummaryCard(
      packageName: packageName,
      packagePrice: packagePrice,
    );
  }

  Widget _buildPaymentMethods(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          AppStrings.paymentMethod,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: AppDimensions.spacing12.h),
        Obx(
          () => Column(
            children: controller.bookingController.paymentMethods
                .map(
                  (PaymentMethodModel method) => Padding(
                    padding: EdgeInsets.only(bottom: AppDimensions.spacing12.h),
                    child: PaymentMethodTile(
                      paymentMethod: method,
                      onTap: () => controller.bookingController
                          .selectPaymentMethod(method.id),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}
