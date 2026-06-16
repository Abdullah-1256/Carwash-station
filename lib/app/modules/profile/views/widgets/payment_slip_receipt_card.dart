import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/payment_slip_model.dart';
import 'package:carwash/app/widgets/app_badge.dart';
import 'package:carwash/app/widgets/brand_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PaymentSlipReceiptCard extends StatelessWidget {
  const PaymentSlipReceiptCard({required this.slip, super.key});

  final PaymentSlipModel slip;

  /// Builds the printable Stripe payment receipt card.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppDimensions.spacing20.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _header(context),
          SizedBox(height: AppDimensions.spacing20.h),
          _amount(context),
          SizedBox(height: AppDimensions.spacing20.h),
          _row(AppStrings.bookingIdLabel, slip.bookingId),
          _row(AppStrings.issuedOn, Helpers.formatShortDate(slip.issuedAt)),
          _row(AppStrings.schedule, slip.schedule),
          _row(AppStrings.carDetails, slip.vehicleName),
          _row(AppStrings.vehicleNumber, slip.vehiclePlate),
          _row(AppStrings.deliveryLocation, slip.location),
          _row(AppStrings.payment, slip.packageName),
          _row(AppStrings.paymentMethod, _paymentMethod),
          _row(AppStrings.transactionId, slip.paymentIntentId),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: <Widget>[
        const BrandMark(size: AppDimensions.icon48),
        SizedBox(width: AppDimensions.spacing12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                AppStrings.appName,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              SizedBox(height: AppDimensions.spacing4.h),
              Text(
                AppStrings.paymentSlips,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const AppBadge(label: AppStrings.paymentPaid),
      ],
    );
  }

  Widget _amount(BuildContext context) {
    return Text(
      Helpers.formatCurrency(slip.amount),
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
        color: AppColors.primary,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _row(String label, String value) {
    if (value.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.only(bottom: AppDimensions.spacing12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: AppDimensions.spacing120.w,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppDimensions.spacing14.sp,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppDimensions.spacing14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get _paymentMethod {
    if (slip.cardLast4.isEmpty) {
      return AppStrings.stripe;
    }
    final String brand = slip.cardBrand.isEmpty
        ? AppStrings.stripeCard
        : slip.cardBrand.toUpperCase();
    return '$brand **** ${slip.cardLast4}';
  }
}
