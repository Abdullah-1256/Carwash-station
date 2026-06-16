import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/modules/home/views/widgets/home_bottom_nav_bar.dart';
import 'package:carwash/app/modules/profile/controllers/profile_controller.dart';
import 'package:carwash/app/modules/profile/views/widgets/profile_menu_tile.dart';
import 'package:carwash/app/modules/profile/views/widgets/profile_stat.dart';
import 'package:carwash/app/modules/profile/views/widgets/vehicle_card.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_avatar.dart';
import 'package:carwash/app/widgets/app_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  /// Builds the profile overview screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const HomeBottomNavBar(
        currentRoute: AppRoutes.profile,
      ),
      body: SafeArea(
        child: Obx(() {
          final String name =
              controller.user.value?.name ?? AppStrings.guestName;
          final String avatarUrl = controller.user.value?.avatarUrl ?? '';
          final String email = controller.user.value?.email ?? '';
          final primaryVehicle =
              controller.vehicles.firstWhereOrNull((vehicle) {
                return vehicle.isPrimary;
              }) ??
              (controller.vehicles.isEmpty ? null : controller.vehicles.first);
          return SingleChildScrollView(
            padding: EdgeInsets.all(AppDimensions.spacing20.w),
            child: Column(
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    SizedBox(width: AppDimensions.icon42.w),
                    Text(
                      AppStrings.profile,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    InkWell(
                      onTap: controller.openEditProfile,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radius20.r,
                      ),
                      child: Container(
                        width: AppDimensions.icon42.w,
                        height: AppDimensions.icon42.w,
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit_outlined),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppDimensions.spacing24.h),
                AppAvatar(
                  name: name,
                  imageUrl: avatarUrl,
                  size: AppDimensions.spacing72,
                ),
                SizedBox(height: AppDimensions.spacing16.h),
                Text(name, style: Theme.of(context).textTheme.titleLarge),
                if (email.isNotEmpty) ...<Widget>[
                  SizedBox(height: AppDimensions.spacing6.h),
                  Text(email, style: Theme.of(context).textTheme.bodyMedium),
                ],
                SizedBox(height: AppDimensions.spacing8.h),
                AppBadge(
                  label: controller.user.value?.tier.isNotEmpty == true
                      ? controller.user.value!.tier
                      : AppStrings.goldTier,
                  backgroundColor: AppColors.accentSoft,
                  foregroundColor: AppColors.coinDark,
                ),
                if (primaryVehicle != null) ...<Widget>[
                  SizedBox(height: AppDimensions.spacing20.h),
                  InkWell(
                    onTap: controller.openVehicles,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radius20.r,
                    ),
                    child: VehicleCard(vehicle: primaryVehicle),
                  ),
                ],
                SizedBox(height: AppDimensions.spacing24.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    ProfileStat(
                      value: '${controller.vehicles.length}',
                      label: AppStrings.vehiclesMenu,
                      icon: Icons.directions_car_outlined,
                    ),
                    ProfileStat(
                      value: '${controller.completedBookings.value}',
                      label: AppStrings.completed,
                      icon: Icons.workspace_premium_outlined,
                    ),
                    ProfileStat(
                      value: '${controller.upcomingBookings.value}',
                      label: AppStrings.upcoming,
                      icon: Icons.schedule_rounded,
                    ),
                    ProfileStat(
                      value:
                          'Rs ${controller.totalSpent.value.toStringAsFixed(0)}',
                      label: AppStrings.totalSpent,
                      icon: Icons.payments_outlined,
                    ),
                  ],
                ),
                SizedBox(height: AppDimensions.spacing24.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacing16.w,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radius24.r,
                    ),
                  ),
                  child: Column(
                    children: <Widget>[
                      ProfileMenuTile(
                        title: AppStrings.vehiclesMenu,
                        icon: Icons.directions_car_outlined,
                        onTap: controller.openVehicles,
                      ),
                      const Divider(),
                      ProfileMenuTile(
                        title: AppStrings.addressesMenu,
                        icon: Icons.location_on_outlined,
                        onTap: controller.openSavedAddresses,
                      ),
                      const Divider(),
                      ProfileMenuTile(
                        title: AppStrings.paymentMenu,
                        icon: Icons.credit_card_outlined,
                        onTap: controller.openPaymentMethods,
                      ),
                      const Divider(),
                      ProfileMenuTile(
                        title: AppStrings.paymentHistoryMenu,
                        icon: Icons.receipt_long_outlined,
                        onTap: controller.openPaymentSlips,
                      ),
                      const Divider(),
                      ProfileMenuTile(
                        title: AppStrings.accountMenu,
                        icon: Icons.verified_user_outlined,
                        onTap: controller.openAccountHistory,
                      ),
                      const Divider(),
                      ProfileMenuTile(
                        title: AppStrings.logout,
                        icon: Icons.logout_rounded,
                        isDanger: true,
                        onTap: controller.logout,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
