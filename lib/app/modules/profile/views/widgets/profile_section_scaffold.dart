import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/modules/profile/controllers/profile_controller.dart';
import 'package:carwash/app/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ProfileSectionScaffold extends StatelessWidget {
  const ProfileSectionScaffold({
    required this.title,
    required this.child,
    super.key,
    this.floatingActionButton,
  });

  final String title;
  final Widget child;
  final Widget? floatingActionButton;

  /// Builds a shared scaffold for profile detail screens.
  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.find<ProfileController>();
    return Scaffold(
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        child: Obx(() {
          return Stack(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.all(AppDimensions.spacing20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        InkWell(
                          onTap: () => Get.back<void>(),
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radius16.r,
                          ),
                          child: Container(
                            width: AppDimensions.icon42.w,
                            height: AppDimensions.icon42.w,
                            decoration: const BoxDecoration(
                              color: AppColors.surface,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: AppDimensions.icon18.sp,
                            ),
                          ),
                        ),
                        SizedBox(width: AppDimensions.spacing16.w),
                        Expanded(
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppDimensions.spacing20.h),
                    Expanded(child: child),
                  ],
                ),
              ),
              if (controller.isLoading.value)
                const Positioned.fill(
                  child: ColoredBox(
                    color: Color(0xCCFFFFFF),
                    child: AppLoader(),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}
