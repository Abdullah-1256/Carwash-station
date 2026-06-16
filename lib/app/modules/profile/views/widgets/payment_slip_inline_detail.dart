import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/data/models/payment_slip_model.dart';
import 'package:carwash/app/modules/profile/controllers/profile_controller.dart';
import 'package:carwash/app/modules/profile/views/widgets/payment_slip_receipt_card.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class PaymentSlipInlineDetail extends StatelessWidget {
  PaymentSlipInlineDetail({
    required this.slip,
    required this.controller,
    super.key,
  });

  final PaymentSlipModel slip;
  final ProfileController controller;
  final GlobalKey _previewKey = GlobalKey();

  /// Builds the inline paid Stripe receipt with export actions.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: AppDimensions.spacing12.h),
      child: Column(
        children: <Widget>[
          RepaintBoundary(
            key: _previewKey,
            child: PaymentSlipReceiptCard(slip: slip),
          ),
          SizedBox(height: AppDimensions.spacing12.h),
          _actions(),
        ],
      ),
    );
  }

  Widget _actions() {
    return Obx(
      () => Row(
        children: <Widget>[
          Expanded(
            child: AppButton(
              label: AppStrings.downloadPdf,
              icon: Icons.picture_as_pdf_rounded,
              isLoading: controller.isPaymentSlipExporting.value,
              onTap: () => controller.downloadPaymentSlipPdf(slip),
            ),
          ),
          SizedBox(width: AppDimensions.spacing12.w),
          Expanded(
            child: AppButton(
              label: AppStrings.downloadImage,
              icon: Icons.image_rounded,
              variant: ButtonVariant.secondary,
              isLoading: controller.isPaymentSlipExporting.value,
              onTap: () => controller.downloadPaymentSlipImage(
                previewKey: _previewKey,
                slip: slip,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
