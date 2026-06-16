import 'package:carwash/app/core/constants/admin_strings.dart';
import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/data/models/admin_washer_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdminBookingActionPanel extends StatelessWidget {
  const AdminBookingActionPanel({
    required this.isAssigningWasher,
    required this.isConfirmingBooking,
    required this.isCompletingBooking,
    required this.isCancellingBooking,
    required this.selectedWasherId,
    required this.washers,
    required this.onWasherChanged,
    required this.onAssignWasher,
    required this.onConfirmBooking,
    required this.onCompleteBooking,
    required this.onCancelBooking,
    super.key,
  });

  final bool isAssigningWasher;
  final bool isConfirmingBooking;
  final bool isCompletingBooking;
  final bool isCancellingBooking;
  final String selectedWasherId;
  final List<AdminWasherModel> washers;
  final ValueChanged<String?> onWasherChanged;
  final VoidCallback onAssignWasher;
  final VoidCallback onConfirmBooking;
  final VoidCallback onCompleteBooking;
  final VoidCallback onCancelBooking;

  /// Builds the booking assignment and status action panel.
  @override
  Widget build(BuildContext context) {
    final bool hasSelectedWasher = washers.any((AdminWasherModel washer) {
      return washer.id == selectedWasherId;
    });
    return Container(
      padding: EdgeInsets.all(AppDimensions.spacing16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            AdminStrings.assignedWasher,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: AppDimensions.spacing12.h),
          DropdownButtonFormField<String>(
            key: ValueKey<String>('washer-$selectedWasherId'),
            initialValue: hasSelectedWasher ? selectedWasherId : null,
            decoration: const InputDecoration(
              labelText: AdminStrings.chooseWasher,
            ),
            items: washers.map((AdminWasherModel washer) {
              return DropdownMenuItem<String>(
                value: washer.id,
                child: Text('${washer.name} • ${washer.phone}'),
              );
            }).toList(),
            onChanged: (isAssigningWasher || isConfirmingBooking || isCompletingBooking || isCancellingBooking) ? null : onWasherChanged,
          ),
          SizedBox(height: AppDimensions.spacing12.h),
          _actionButton(
            context,
            label: AdminStrings.assignWasher,
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.surface,
            isLoading: isAssigningWasher,
            onTap: onAssignWasher,
          ),
          SizedBox(height: AppDimensions.spacing16.h),
          Text(
            AdminStrings.bookingStatus,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: AppDimensions.spacing12.h),
          _actionButton(
            context,
            label: AdminStrings.confirmBooking,
            backgroundColor: AppColors.info,
            foregroundColor: AppColors.surface,
            isLoading: isConfirmingBooking,
            onTap: onConfirmBooking,
          ),
          SizedBox(height: AppDimensions.spacing10.h),
          _actionButton(
            context,
            label: AdminStrings.completeBooking,
            backgroundColor: AppColors.success,
            foregroundColor: AppColors.surface,
            isLoading: isCompletingBooking,
            onTap: onCompleteBooking,
          ),
          SizedBox(height: AppDimensions.spacing10.h),
          _actionButton(
            context,
            label: AdminStrings.cancelBooking,
            backgroundColor: AppColors.danger,
            foregroundColor: AppColors.surface,
            isLoading: isCancellingBooking,
            onTap: onCancelBooking,
          ),
        ],
      ),
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required String label,
    required Color backgroundColor,
    required Color foregroundColor,
    required bool isLoading,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: AppDimensions.buttonHeight.h,
      child: ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: AppDimensions.spacing20.w,
                height: AppDimensions.spacing20.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foregroundColor,
                ),
              )
            : Text(label, style: Theme.of(context).textTheme.labelLarge),
      ),
    );
  }
}
