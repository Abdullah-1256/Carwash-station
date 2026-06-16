import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/data/models/payment_method_model.dart';
import 'package:carwash/app/modules/profile/controllers/profile_controller.dart';
import 'package:carwash/app/modules/profile/views/widgets/profile_info_tile.dart';
import 'package:carwash/app/modules/profile/views/widgets/profile_section_scaffold.dart';
import 'package:carwash/app/widgets/app_badge.dart';
import 'package:carwash/app/widgets/app_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class PaymentMethodsView extends GetView<ProfileController> {
  const PaymentMethodsView({super.key});

  /// Builds the payment methods screen.
  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: AppStrings.paymentMethods,
      child: Obx(() {
        if (controller.paymentMethods.isEmpty) {
          return const AppEmptyState(
            title: AppStrings.paymentMethods,
            subtitle: AppStrings.noPaymentMethods,
          );
        }
        return ListView.separated(
          itemCount: controller.paymentMethods.length,
          separatorBuilder: (_, __) =>
              SizedBox(height: AppDimensions.spacing12.h),
          itemBuilder: (BuildContext context, int index) {
            final PaymentMethodModel method = controller.paymentMethods[index];
            return ProfileInfoTile(
              title: method.title,
              subtitle: method.subtitle,
              icon: _iconForMethod(method.iconKey),
              trailing: method.isSelected
                  ? const AppBadge(label: AppStrings.defaultPaymentMethod)
                  : null,
            );
          },
        );
      }),
    );
  }

  IconData _iconForMethod(String iconKey) {
    if (iconKey.toLowerCase().contains('wallet')) {
      return Icons.account_balance_wallet_outlined;
    }
    if (iconKey.toLowerCase().contains('cash')) {
      return Icons.payments_outlined;
    }
    return Icons.credit_card_outlined;
  }
}
