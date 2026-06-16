import 'package:carwash/app/core/constants/admin_strings.dart';
import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/admin_booking_model.dart';
import 'package:carwash/app/data/models/admin_user_summary_model.dart';
import 'package:carwash/app/modules/admin/views/widgets/admin_status_badge.dart';
import 'package:carwash/app/widgets/app_avatar.dart';
import 'package:carwash/app/widgets/app_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdminUserHistorySheet extends StatelessWidget {
  const AdminUserHistorySheet({
    required this.user,
    required this.bookings,
    super.key,
  });

  final AdminUserSummaryModel user;
  final List<AdminBookingModel> bookings;

  /// Builds the bottom sheet for user details and booking history.
  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.88,
      child: Padding(
        padding: EdgeInsets.all(AppDimensions.spacing20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                AppAvatar(
                  name: user.name,
                  imageUrl: user.avatarUrl,
                  size: AppDimensions.spacing48,
                ),
                SizedBox(width: AppDimensions.spacing12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        user.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      SizedBox(height: AppDimensions.spacing4.h),
                      Text(
                        user.email,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: AppDimensions.spacing16.h),
            Text(
              AdminStrings.userHistory,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: AppDimensions.spacing12.h),
            Expanded(
              child: bookings.isEmpty
                  ? const AppEmptyState(
                      title: AdminStrings.noBookings,
                      subtitle: AdminStrings.userHistoryEmptySubtitle,
                    )
                  : ListView.separated(
                      itemCount: bookings.length,
                      separatorBuilder: (_, __) =>
                          SizedBox(height: AppDimensions.spacing12.h),
                      itemBuilder: (BuildContext context, int index) {
                        final AdminBookingModel booking = bookings[index];
                        return Container(
                          padding: EdgeInsets.all(AppDimensions.spacing14.w),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundSoft,
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radius16.r,
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      booking.serviceName,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleSmall,
                                    ),
                                    SizedBox(height: AppDimensions.spacing4.h),
                                    Text(
                                      Helpers.formatPakistanDateTime(
                                        booking.scheduledAt,
                                      ),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              AdminStatusBadge(
                                label: booking.status,
                                kind: AdminStatusKind.booking,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
