import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/data/models/admin_payment_model.dart';
import 'package:carwash/app/modules/admin/views/widgets/admin_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdminPaymentCard extends StatelessWidget {
  const AdminPaymentCard({
    required this.payment,
    required this.dateLabel,
    super.key,
  });

  final AdminPaymentModel payment;
  final String dateLabel;

  /// Builds a payment summary card for the admin payments screen.
  @override
  Widget build(BuildContext context) {
    return Container(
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
              _methodAvatar(),
              SizedBox(width: AppDimensions.spacing12.w),
              Expanded(child: _paymentInfo(context)),
              AdminStatusBadge(
                label: payment.statusLabel,
                kind: AdminStatusKind.payment,
              ),
            ],
          ),
          SizedBox(height: AppDimensions.spacing12.h),
          Text(
            'Rs ${payment.amount.toStringAsFixed(0)}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: AppDimensions.spacing8.h),
          Text(
            dateLabel,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (payment.stripePaymentIntentId.trim().isNotEmpty) ...<Widget>[
            SizedBox(height: AppDimensions.spacing8.h),
            Text(
              payment.stripePaymentIntentId,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _methodAvatar() {
    final bool stripe = payment.isStripe;
    return Container(
      width: AppDimensions.spacing40.w,
      height: AppDimensions.spacing40.w,
      decoration: BoxDecoration(
        color: stripe
            ? AppColors.info.withValues(alpha: 0.14)
            : AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
      ),
      child: Icon(
        stripe ? Icons.credit_card_rounded : Icons.payments_rounded,
        color: stripe ? AppColors.info : AppColors.accent,
      ),
    );
  }

  Widget _paymentInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          payment.customerName.isEmpty ? '-' : payment.customerName,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: AppDimensions.spacing4.h),
        Text(
          payment.paymentMethodLabel,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (payment.serviceName.trim().isNotEmpty) ...<Widget>[
          SizedBox(height: AppDimensions.spacing4.h),
          Text(
            payment.serviceName,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
