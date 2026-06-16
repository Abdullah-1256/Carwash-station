import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppointmentSummaryCard extends StatelessWidget {
  const AppointmentSummaryCard({
    required this.packageName,
    required this.packagePrice,
    super.key,
  });

  final String packageName;
  final num packagePrice;

  /// Builds a payment-ready appointment order summary.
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
          Text(
            AppStrings.orderSummary,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: AppDimensions.spacing16.h),
          _summaryRow(context, AppStrings.selectedPackage, packageName),
          _summaryRow(
            context,
            AppStrings.serviceFee,
            Helpers.formatCurrency(packagePrice),
          ),
          const Divider(),
          _summaryRow(
            context,
            AppStrings.total,
            Helpers.formatCurrency(packagePrice),
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    BuildContext context,
    String title,
    String value, {
    bool bold = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppDimensions.spacing10.h),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(title, style: _textStyle(context, bold))),
          Text(value, style: _valueStyle(context, bold)),
        ],
      ),
    );
  }

  TextStyle? _textStyle(BuildContext context, bool bold) {
    return Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: AppColors.textSecondary,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
    );
  }

  TextStyle? _valueStyle(BuildContext context, bool bold) {
    return Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: AppColors.textPrimary,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
    );
  }
}
