import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/payment_slip_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PaymentSlipCard extends StatelessWidget {
  const PaymentSlipCard({
    required this.slip,
    required this.onTap,
    super.key,
    this.isLoading = false,
    this.isExpanded = false,
  });

  final PaymentSlipModel slip;
  final VoidCallback onTap;
  final bool isLoading;
  final bool isExpanded;

  /// Builds a tappable paid Stripe slip summary card.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
      child: Container(
        padding: EdgeInsets.all(AppDimensions.spacing16.w),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
        ),
        child: Row(
          children: <Widget>[
            _amountBox(context),
            SizedBox(width: AppDimensions.spacing12.w),
            Expanded(child: _copy(context)),
            SizedBox(width: AppDimensions.spacing12.w),
            isLoading ? _loader() : _chevron(),
          ],
        ),
      ),
    );
  }

  Widget _copy(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                slip.vehicleLabel,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        SizedBox(height: AppDimensions.spacing6.h),
        Text(_subtitle, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }

  Widget _amountBox(BuildContext context) {
    return Container(
      width: AppDimensions.spacing96.w,
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.spacing10.w,
        vertical: AppDimensions.spacing8.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppDimensions.radius12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            AppStrings.payment,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppDimensions.spacing4.h),
          Text(
            Helpers.formatCurrency(slip.amount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _loader() {
    return SizedBox(
      width: AppDimensions.icon20.w,
      height: AppDimensions.icon20.w,
      child: const CircularProgressIndicator(strokeWidth: 2),
    );
  }

  Widget _chevron() {
    return Icon(
      isExpanded
          ? Icons.keyboard_arrow_up_rounded
          : Icons.chevron_right_rounded,
    );
  }

  String get _subtitle {
    final List<String> parts = <String>[];
    if (slip.bookingId.isNotEmpty) {
      parts.add('${AppStrings.bookingLabel} ${slip.bookingId}');
    }
    if (slip.location.isNotEmpty) {
      parts.add(slip.location);
    }
    return parts.join(' - ');
  }
}
