import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/data/models/payment_slip_model.dart';
import 'package:carwash/app/modules/profile/controllers/profile_controller.dart';
import 'package:carwash/app/modules/profile/views/widgets/payment_slip_card.dart';
import 'package:carwash/app/modules/profile/views/widgets/payment_slip_inline_detail.dart';
import 'package:carwash/app/modules/profile/views/widgets/profile_section_scaffold.dart';
import 'package:carwash/app/widgets/app_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class PaymentSlipsView extends GetView<ProfileController> {
  const PaymentSlipsView({super.key});

  /// Builds the payment slips screen.
  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: AppStrings.paymentSlips,
      child: Obx(() {
        final List<PaymentSlipModel> slips = controller.paidStripePaymentSlips;
        if (slips.isEmpty) {
          return const AppEmptyState(
            title: AppStrings.paymentSlips,
            subtitle: AppStrings.noPaidStripeSlips,
          );
        }
        return ListView.separated(
          itemCount: slips.length,
          separatorBuilder: (_, __) =>
              SizedBox(height: AppDimensions.spacing12.h),
          itemBuilder: (BuildContext context, int index) {
            final PaymentSlipModel slip = slips[index];
            final PaymentSlipModel? details = controller
                .visiblePaymentSlipDetails(slip);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PaymentSlipCard(
                  slip: slip,
                  isLoading: controller.loadingPaymentSlipId.value == slip.id,
                  isExpanded: details != null,
                  onTap: () => controller.togglePaymentSlipDetails(slip),
                ),
                if (details != null)
                  PaymentSlipInlineDetail(
                    slip: details,
                    controller: controller,
                  ),
              ],
            );
          },
        );
      }),
    );
  }
}
