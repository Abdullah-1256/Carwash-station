import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/data/models/booking_model.dart';
import 'package:carwash/app/modules/booking/controllers/tracking_controller.dart';
import 'package:carwash/app/widgets/app_badge.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:carwash/app/widgets/app_empty_state.dart';
import 'package:carwash/app/widgets/map_canvas.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

part 'tracking_view_sections.dart';
part 'tracking_view_bottom_card.dart';

class TrackingView extends GetView<TrackingController> {
  const TrackingView({super.key});

  /// Builds the live tracking screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          final BookingModel? booking = controller.booking;
          if (booking == null) {
            return AppEmptyState(
              title: AppStrings.bookings,
              subtitle: AppStrings.emptyMessage,
              buttonLabel: AppStrings.viewDetails,
              onTap: controller.openBookings,
            );
          }
          if (controller.isBookingExpired) {
            return AppEmptyState(
              title: AppStrings.orderExpired,
              subtitle: booking.schedule,
              buttonLabel: AppStrings.viewDetails,
              onTap: controller.openBookings,
            );
          }
          if (controller.destinationPoint == null) {
            return AppEmptyState(
              title: AppStrings.locationUnavailable,
              subtitle: booking.address,
              buttonLabel: AppStrings.viewDetails,
              onTap: controller.openBookings,
            );
          }
          return _buildTrackingLayout(context, booking);
        }),
      ),
    );
  }
}
