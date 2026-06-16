import 'package:carwash/app/core/constants/admin_strings.dart';
import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/modules/admin/controllers/admin_controller.dart';
import 'package:carwash/app/modules/admin/views/widgets/admin_booking_action_panel.dart';
import 'package:carwash/app/modules/admin/views/widgets/admin_detail_section.dart';
import 'package:carwash/app/modules/admin/views/widgets/admin_page_scaffold.dart';
import 'package:carwash/app/modules/admin/views/widgets/admin_status_badge.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_empty_state.dart';
import 'package:carwash/app/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class AdminBookingDetailView extends GetView<AdminController> {
  const AdminBookingDetailView({super.key});

  /// Builds the booking detail screen used by admins.
  @override
  Widget build(BuildContext context) {
    controller.prepareBookingDetail(Get.arguments as String?);
    return AdminPageScaffold(
      title: AdminStrings.bookingDetailTitle,
      currentRoute: AppRoutes.adminBookingDetail,
      showBackButton: true,
      child: Obx(() {
        final booking = controller.selectedBooking;
        if (controller.isLoading.value && booking == null) {
          return const AppLoader();
        }
        if (booking == null) {
          return const AppEmptyState(
            title: AdminStrings.noBookings,
            subtitle: AdminStrings.missingBookingSubtitle,
          );
        }
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => controller.loadAdminData(forceRefresh: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: <Widget>[
              Wrap(
                spacing: AppDimensions.spacing8.w,
                runSpacing: AppDimensions.spacing8.h,
                children: <Widget>[
                  AdminStatusBadge(
                    label: booking.status,
                    kind: AdminStatusKind.booking,
                  ),
                  AdminStatusBadge(
                    label: booking.paymentStatusLabel,
                    kind: AdminStatusKind.payment,
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing16.h),
              AdminDetailSection(
                title: AdminStrings.customerInfo,
                items: <MapEntry<String, String>>[
                  MapEntry<String, String>(
                    AdminStrings.customerName,
                    booking.customerName,
                  ),
                  MapEntry<String, String>(
                    AdminStrings.emailLabel,
                    booking.customerEmail,
                  ),
                  MapEntry<String, String>(
                    AdminStrings.phoneLabel,
                    booking.customerPhone,
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing12.h),
              AdminDetailSection(
                title: AdminStrings.serviceInfo,
                items: <MapEntry<String, String>>[
                  MapEntry<String, String>(
                    AdminStrings.serviceName,
                    booking.serviceName,
                  ),
                  MapEntry<String, String>(
                    AdminStrings.packageLabel,
                    booking.packageLabel,
                  ),
                  MapEntry<String, String>(
                    AdminStrings.bookingDateTime,
                    controller.formatDateTime(booking.scheduledAt),
                  ),
                  MapEntry<String, String>(
                    AdminStrings.amount,
                    'Rs ${booking.price.toStringAsFixed(0)}',
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing12.h),
              AdminDetailSection(
                title: AdminStrings.vehicleInfo,
                items: <MapEntry<String, String>>[
                  MapEntry<String, String>(
                    AdminStrings.vehicleLabel,
                    booking.vehicle,
                  ),
                  MapEntry<String, String>(
                    AdminStrings.plateLabel,
                    booking.vehiclePlate,
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing12.h),
              AdminDetailSection(
                title: AdminStrings.locationInfo,
                items: <MapEntry<String, String>>[
                  MapEntry<String, String>(
                    AdminStrings.addressLabel,
                    booking.address,
                  ),
                  MapEntry<String, String>(
                    AdminStrings.assignedWasher,
                    booking.washerName.isEmpty ? '-' : booking.washerName,
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing12.h),
              AdminDetailSection(
                title: AdminStrings.paymentInfo,
                items: <MapEntry<String, String>>[
                  MapEntry<String, String>(
                    AdminStrings.methodLabel,
                    booking.paymentMethodLabel,
                  ),
                  MapEntry<String, String>(
                    AdminStrings.statusLabel,
                    booking.paymentStatusLabel,
                  ),
                  MapEntry<String, String>(
                    AdminStrings.amount,
                    'Rs ${booking.price.toStringAsFixed(0)}',
                  ),
                  MapEntry<String, String>(
                    AdminStrings.stripePaymentId,
                    booking.stripePaymentIntentId.trim().isEmpty
                        ? AdminStrings.noStripePaymentId
                        : booking.stripePaymentIntentId,
                  ),
                  MapEntry<String, String>(
                    AdminStrings.paymentDate,
                    controller.formatDateTime(booking.paymentDate),
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing12.h),
              AdminBookingActionPanel(
                isAssigningWasher: controller.isAssigningWasher.value,
                isConfirmingBooking: controller.isConfirmingBooking.value,
                isCompletingBooking: controller.isCompletingBooking.value,
                isCancellingBooking: controller.isCancellingBooking.value,
                selectedWasherId: controller.selectedWasherId.value,
                washers: controller.washers.toList(growable: false),
                onWasherChanged: controller.setSelectedWasherId,
                onAssignWasher: controller.assignSelectedWasher,
                onConfirmBooking: controller.confirmSelectedBooking,
                onCompleteBooking: controller.completeSelectedBooking,
                onCancelBooking: controller.cancelSelectedBooking,
              ),
            ],
          ),
        );
      }),
    );
  }
}
