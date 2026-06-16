import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/modules/admin/controllers/admin_controller.dart';
import 'package:carwash/app/modules/admin/views/widgets/admin_bottom_nav_bar.dart';
import 'package:carwash/app/widgets/responsive_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class AdminPageScaffold extends StatelessWidget {
  const AdminPageScaffold({
    required this.title,
    required this.currentRoute,
    required this.child,
    super.key,
    this.actions = const <Widget>[],
    this.showBackButton = false,
  });

  final String title;
  final String currentRoute;
  final Widget child;
  final List<Widget> actions;
  final bool showBackButton;

  /// Builds the shared scaffold used across admin pages.
  @override
  Widget build(BuildContext context) {
    final AdminController controller = Get.find<AdminController>();
    return Scaffold(
      bottomNavigationBar: AdminBottomNavBar(
        currentRoute: currentRoute,
      ),
      body: SafeArea(
        child: ResponsiveBuilder(
          mobile: _buildBody(context, controller),
          tablet: ResponsiveContainer(child: _buildBody(context, controller)),
          desktop: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 1120.w),
              child: _buildBody(context, controller),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AdminController controller) {
    return Padding(
      padding: EdgeInsets.all(AppDimensions.spacing20.w),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              _leadingButton(context),
              SizedBox(width: AppDimensions.spacing12.w),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              ...actions,
              IconButton(
                onPressed: controller.logout,
                icon: const Icon(Icons.logout_rounded),
                color: AppColors.textPrimary,
              ),
            ],
          ),
          SizedBox(height: AppDimensions.spacing20.h),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _leadingButton(BuildContext context) {
    return InkWell(
      onTap: !showBackButton
          ? null
          : () {
              if (Get.key.currentState?.canPop() ?? false) {
                Get.back<void>();
              }
            },
      borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
      child: Container(
        width: AppDimensions.spacing40.w,
        height: AppDimensions.spacing40.w,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
        ),
        child: Icon(
          showBackButton
              ? Icons.arrow_back_ios_new_rounded
              : Icons.admin_panel_settings_rounded,
          size: AppDimensions.icon20.sp,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
