import 'package:carwash/app/core/constants/admin_strings.dart';
import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/modules/admin/controllers/admin_controller.dart';
import 'package:carwash/app/modules/admin/views/widgets/admin_page_scaffold.dart';
import 'package:carwash/app/modules/admin/views/widgets/admin_user_card.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_empty_state.dart';
import 'package:carwash/app/widgets/app_error_state.dart';
import 'package:carwash/app/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class AdminUsersView extends GetView<AdminController> {
  const AdminUsersView({super.key});

  /// Builds the admin users management screen.
  @override
  Widget build(BuildContext context) {
    return AdminPageScaffold(
      title: AdminStrings.usersTitle,
      currentRoute: AppRoutes.adminUsers,
      child: Obx(() {
        if (controller.isLoading.value && controller.users.isEmpty) {
          return const AppLoader();
        }
        if (controller.errorMessage.isNotEmpty && controller.users.isEmpty) {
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
              if (controller.users.isEmpty)
                const AppEmptyState(
                  title: AdminStrings.noUsers,
                  subtitle: AdminStrings.usersEmptySubtitle,
                )
              else
                ...controller.users.map((user) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: AppDimensions.spacing12.h),
                    child: AdminUserCard(
                      user: user,
                      joinedLabel: controller.formatDate(user.joinedAt),
                      onTap: () => controller.openUserHistory(user),
                    ),
                  );
                }),
            ],
          ),
        );
      }),
    );
  }
}
