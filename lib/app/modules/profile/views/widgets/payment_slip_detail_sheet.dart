import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/data/models/payment_slip_model.dart';
import 'package:carwash/app/modules/profile/controllers/profile_controller.dart';
import 'package:carwash/app/modules/profile/views/widgets/payment_slip_receipt_card.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class PaymentSlipDetailSheet extends StatelessWidget {
  PaymentSlipDetailSheet({
    required this.slip,
    required this.controller,
    super.key,
  });

  final PaymentSlipModel slip;
  final ProfileController controller;
  final GlobalKey _previewKey = GlobalKey();

  /// Builds the paid Stripe receipt sheet with export actions.
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        constraints: BoxConstraints(maxHeight: 0.86.sh),
        padding: EdgeInsets.all(AppDimensions.spacing20.w),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radius24.r),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _handle(),
              SizedBox(height: AppDimensions.spacing16.h),
              RepaintBoundary(
                key: _previewKey,
                child: PaymentSlipReceiptCard(slip: slip),
              ),
              SizedBox(height: AppDimensions.spacing16.h),
              _actions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _handle() {
    return Container(
      width: AppDimensions.spacing40.w,
      height: AppDimensions.spacing4.h,
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(AppDimensions.radius8.r),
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
