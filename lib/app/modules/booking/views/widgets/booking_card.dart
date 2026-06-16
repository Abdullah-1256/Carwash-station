import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/booking_model.dart';
import 'package:carwash/app/widgets/app_badge.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({
    required this.booking,
    required this.onTrack,
    required this.onReview,
    super.key,
  });

  final BookingModel booking;
  final VoidCallback onTrack;
  final VoidCallback onReview;

  /// Builds a booking history card.
  @override
  Widget build(BuildContext context) {
    final bool isUpcoming = booking.status == AppStrings.upcoming;
    final String vehicleLabel = booking.vehiclePlate.isEmpty
        ? booking.vehicle
        : '${booking.vehicle} - ${booking.vehiclePlate}';
    return Container(
      padding: EdgeInsets.all(AppDimensions.spacing16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.calendar_month_rounded,
                color: isUpcoming ? AppColors.primary : AppColors.textMuted,
              ),
              SizedBox(width: AppDimensions.spacing12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      booking.status,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      booking.schedule,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(Icons.more_vert_rounded, size: AppDimensions.icon20.sp),
            ],
          ),
          SizedBox(height: AppDimensions.spacing12.h),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: AppDimensions.spacing8.w,
              runSpacing: AppDimensions.spacing8.h,
              children: booking.badges
                  .map((String badge) => AppBadge(label: badge))
                  .toList(),
            ),
          ),
          if (vehicleLabel.isNotEmpty) ...<Widget>[
            SizedBox(height: AppDimensions.spacing8.h),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                vehicleLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          SizedBox(height: AppDimensions.spacing12.h),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  label: isUpcoming ? AppStrings.track : AppStrings.rebook,
                  variant: ButtonVariant.outline,
                  onTap: onTrack,
                ),
              ),
              SizedBox(width: AppDimensions.spacing12.w),
              Expanded(
                child: AppButton(
                  label: isUpcoming ? AppStrings.cancel : AppStrings.review,
                  onTap: onReview,
                ),
              ),
            ],
          ),
          SizedBox(height: AppDimensions.spacing8.h),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              Helpers.formatCurrency(booking.amount),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
