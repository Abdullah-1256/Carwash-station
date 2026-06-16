import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/data/models/payment_method_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PaymentMethodTile extends StatelessWidget {
  const PaymentMethodTile({
    required this.paymentMethod,
    required this.onTap,
    super.key,
  });

  final PaymentMethodModel paymentMethod;
  final VoidCallback onTap;

  /// Builds a selectable payment method row.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppDimensions.spacing16.w,
          vertical: AppDimensions.spacing14.h,
        ),
        decoration: BoxDecoration(
          color: paymentMethod.isSelected
              ? AppColors.primaryLight
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
          border: Border.all(
            color: paymentMethod.isSelected
                ? AppColors.primary
                : AppColors.divider,
          ),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radius12.r),
              ),
              alignment: Alignment.center,
              child: Text(
                _symbolFor(paymentMethod.iconKey),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            SizedBox(width: AppDimensions.spacing12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    paymentMethod.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    paymentMethod.subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Icon(
              paymentMethod.isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: paymentMethod.isSelected
                  ? AppColors.primary
                  : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  String _symbolFor(String key) {
    switch (key) {
      case 'card':
        return AppStrings.stripeCard;
      case 'wallet':
        return '₽';
      case 'walletAlt':
        return '◉';
      case 'cash':
        return '₨';
      default:
        return '💳';
    }
  }
}
