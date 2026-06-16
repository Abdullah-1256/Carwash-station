import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/data/models/admin_booking_model.dart';
import 'package:carwash/app/modules/admin/views/widgets/admin_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdminBookingCard extends StatelessWidget {
  const AdminBookingCard({
    required this.booking,
    required this.dateTimeLabel,
    required this.onTap,
    super.key,
  });

  final AdminBookingModel booking;
  final String dateTimeLabel;
  final VoidCallback onTap;

  /// Builds a booking summary card for admin list views.
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
        child: Container(
          padding: EdgeInsets.all(AppDimensions.spacing16.w),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: _customerInfo(context)),
                  SizedBox(width: AppDimensions.spacing12.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      AdminStatusBadge(
                        label: booking.status,
                        kind: AdminStatusKind.booking,
                      ),
                      SizedBox(height: AppDimensions.spacing8.h),
                      AdminStatusBadge(
                        label: booking.paymentStatusLabel,
                        kind: AdminStatusKind.payment,
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing12.h),
              Text(
                booking.serviceName.isEmpty ? '-' : booking.serviceName,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: AppDimensions.spacing8.h),
              _metaRow(
                context,
                icon: Icons.schedule_rounded,
                label: dateTimeLabel,
                showArrow: true,
              ),
              SizedBox(height: AppDimensions.spacing6.h),
              _metaRow(
                context,
                icon: Icons.payments_rounded,
                label: 'Rs ${booking.price.toStringAsFixed(0)}',
                showArrow: false,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _customerInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          booking.customerName.isEmpty ? '-' : booking.customerName,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (booking.customerPhone.trim().isNotEmpty) ...<Widget>[
          SizedBox(height: AppDimensions.spacing4.h),
          Text(
            booking.customerPhone,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _metaRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    bool showArrow = true,
  }) {
    return Row(
      children: <Widget>[
        Icon(
          icon,
          size: AppDimensions.icon16.sp,
          color: AppColors.textSecondary,
        ),
        SizedBox(width: AppDimensions.spacing8.w),
        Expanded(
          child: Text(
            label.isEmpty ? '-' : label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (showArrow)
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: AppDimensions.icon16.sp,
            color: AppColors.textMuted,
          ),
      ],
    );
  }
}
