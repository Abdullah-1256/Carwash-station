import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/modules/home/controllers/home_controller.dart';
import 'package:carwash/app/modules/home/views/widgets/home_bottom_nav_bar.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_badge.dart';
import 'package:carwash/app/widgets/app_metric_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class RewardsView extends GetView<HomeController> {
  const RewardsView({super.key});

  /// Builds the rewards summary screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const HomeBottomNavBar(
        currentRoute: AppRoutes.rewards,
      ),
      body: SafeArea(
        child: Obx(
          () => SingleChildScrollView(
            padding: EdgeInsets.all(AppDimensions.spacing20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  AppStrings.rewardsTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                SizedBox(height: AppDimensions.spacing8.h),
                Text(
                  AppStrings.rewardsSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                SizedBox(height: AppDimensions.spacing20.h),
                Container(
                  constraints: BoxConstraints(
                    minHeight:
                        (AppDimensions.spacing120 + AppDimensions.spacing56).h,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacing24.w,
                    vertical: AppDimensions.spacing32.h,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: AppColors.bannerGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radius24.r,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: <Widget>[
                      const AppBadge(
                        label: AppStrings.goldTier,
                        backgroundColor: AppColors.accentSoft,
                        foregroundColor: AppColors.coinDark,
                      ),
                      SizedBox(height: AppDimensions.spacing16.h),
                      Text(
                        AppStrings.rewardsTitle,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(color: AppColors.surface),
                      ),
                      SizedBox(height: AppDimensions.spacing8.h),
                      Text(
                        '${controller.completedBookings.value} ${AppStrings.completedRewardsBookings}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.surface.withValues(alpha: 0.76),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppDimensions.spacing20.h),
                Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: AppMetricCard(
                            label: AppStrings.rewardPoints,
                            value: '${controller.rewardPoints.value} pts',
                            icon: Icons.stars_rounded,
                            subtitle: AppStrings.goldTier,
                            backgroundColor: AppColors.surface.withValues(
                              alpha: 0.58,
                            ),
                            foregroundColor: AppColors.textPrimary,
                            iconBackgroundColor: AppColors.surface.withValues(
                              alpha: 0.84,
                            ),
                            borderColor: AppColors.surface.withValues(
                              alpha: 0.42,
                            ),
                          ),
                        ),
                        SizedBox(width: AppDimensions.spacing12.w),
                        Expanded(
                          child: AppMetricCard(
                            label: AppStrings.pointsToNextTier,
                            value: '${controller.pointsToNextTier.value} pts',
                            icon: Icons.workspace_premium_rounded,
                            subtitle: AppStrings.platinumTier,
                            backgroundColor: AppColors.surface.withValues(
                              alpha: 0.58,
                            ),
                            foregroundColor: AppColors.textPrimary,
                            iconBackgroundColor: AppColors.surface.withValues(
                              alpha: 0.84,
                            ),
                            borderColor: AppColors.surface.withValues(
                              alpha: 0.42,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: AppDimensions.spacing20.h),
                _statTile(
                  context,
                  icon: Icons.workspace_premium_rounded,
                  label:
                      '${controller.completedBookings.value} ${AppStrings.completedRewardsBookings}',
                ),
                _statTile(
                  context,
                  icon: Icons.schedule_rounded,
                  label:
                      '${controller.upcomingCount.value} ${AppStrings.upcomingWashesLabel}',
                ),
                _statTile(
                  context,
                  icon: Icons.payments_outlined,
                  label:
                      '${AppStrings.totalSpent}: Rs ${controller.totalSpent.value.toStringAsFixed(0)}',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statTile(
    BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: AppDimensions.spacing12.h),
      padding: EdgeInsets.all(AppDimensions.spacing16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          SizedBox(width: AppDimensions.spacing12.w),
          Expanded(
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
