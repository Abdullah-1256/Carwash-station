import 'package:carwash/app/core/constants/admin_strings.dart';
import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/modules/admin/controllers/admin_controller.dart';
import 'package:carwash/app/modules/admin/views/widgets/admin_page_scaffold.dart';
import 'package:carwash/app/modules/admin/views/widgets/admin_payment_card.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_empty_state.dart';
import 'package:carwash/app/widgets/app_error_state.dart';
import 'package:carwash/app/widgets/app_loader.dart';
import 'package:carwash/app/widgets/app_metric_card.dart';
import 'package:carwash/app/widgets/responsive_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class AdminPaymentsView extends GetView<AdminController> {
  const AdminPaymentsView({super.key});

  /// Builds the admin payments overview screen.
  @override
  Widget build(BuildContext context) {
    return AdminPageScaffold(
      title: AdminStrings.paymentsTitle,
      currentRoute: AppRoutes.adminPayments,
      child: Obx(() {
        if (controller.isLoading.value && controller.payments.isEmpty) {
          return const AppLoader();
        }
        if (controller.errorMessage.isNotEmpty && controller.payments.isEmpty) {
          return AppErrorState(
            message: controller.errorMessage.value,
            onRetry: () => controller.loadAdminData(forceRefresh: true),
          );
        }
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => controller.loadAdminData(forceRefresh: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: <Widget>[
              ResponsiveGrid(
                mobileCrossAxisCount: 2,
                tabletCrossAxisCount: 2,
                desktopCrossAxisCount: 4,
                childAspectRatio: 1.05,
                children: <Widget>[
                  _metricCard(
                    label: AdminStrings.totalRevenue,
                    value:
                        'Rs ${controller.filteredPaymentsTotal.toStringAsFixed(0)}',
                    icon: Icons.account_balance_wallet_rounded,
                    color: AppColors.success,
                  ),
                  _metricCard(
                    label: AdminStrings.totalTransactions,
                    value: '${controller.filteredTransactionsCount}',
                    icon: Icons.receipt_long_rounded,
                    color: AppColors.info,
                  ),
                  _metricCard(
                    label: AdminStrings.stripePayments,
                    value: 'Rs ${controller.stripePaymentsTotal.toStringAsFixed(0)}',
                    icon: Icons.credit_card_rounded,
                    color: AppColors.primary,
                  ),
                  _metricCard(
                    label: AdminStrings.cashPayments,
                    value: 'Rs ${controller.cashPaymentsTotal.toStringAsFixed(0)}',
                    icon: Icons.payments_rounded,
                    color: AppColors.accent,
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing16.h),
              Wrap(
                spacing: AppDimensions.spacing8.w,
                runSpacing: AppDimensions.spacing8.h,
                children: controller.paymentFilterOptions.map((String option) {
                  return ChoiceChip(
                    label: Text(option),
                    selected: controller.selectedPaymentFilter.value == option,
                    selectedColor: AppColors.primaryLight,
                    labelStyle: TextStyle(
                      color: controller.selectedPaymentFilter.value == option
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                    onSelected: (_) => controller.setPaymentFilter(option),
                  );
                }).toList(),
              ),
              SizedBox(height: AppDimensions.spacing16.h),
              if (controller.filteredPayments.isEmpty)
                const AppEmptyState(
                  title: AdminStrings.noPayments,
                  subtitle: AdminStrings.paymentsEmptySubtitle,
                )
              else
                ...controller.filteredPayments.map((payment) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: AppDimensions.spacing12.h),
                    child: AdminPaymentCard(
                      payment: payment,
                      dateLabel: controller.formatDateTime(payment.createdAt),
                    ),
                  );
                }),
            ],
          ),
        );
      }),
    );
  }

  Widget _metricCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return AppMetricCard(
      label: label,
      value: value,
      icon: icon,
      backgroundColor: color.withValues(alpha: 0.12),
      foregroundColor: color,
      iconBackgroundColor: color.withValues(alpha: 0.18),
      borderColor: color.withValues(alpha: 0.22),
    );
  }
}
