import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class HomeBottomNavBar extends StatelessWidget {
  const HomeBottomNavBar({required this.currentRoute, super.key});

  final String currentRoute;

  /// Builds the bottom navigation used across the main app destinations.
  @override
  Widget build(BuildContext context) {
    const List<String> routes = <String>[
      AppRoutes.home,
      AppRoutes.explore,
      AppRoutes.bookings,
      AppRoutes.rewards,
      AppRoutes.profile,
    ];
    const List<String> labels = <String>[
      AppStrings.homeTab,
      AppStrings.exploreTab,
      AppStrings.bookingsTab,
      AppStrings.rewardsTab,
      AppStrings.profileTab,
    ];
    const List<IconData> icons = <IconData>[
      Icons.home_rounded,
      Icons.travel_explore_rounded,
      Icons.calendar_month_rounded,
      Icons.redeem_rounded,
      Icons.person_outline_rounded,
    ];
    final int selectedIndex = routes.indexOf(_selectedRoute(currentRoute));

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.spacing20.w,
        vertical: AppDimensions.spacing12.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: AppDimensions.cardShadowBlur.r,
            offset: Offset(0, -AppDimensions.spacing4.h),
          ),
        ],
      ),
      child: Row(
        children: List<Widget>.generate(labels.length, (int index) {
          final bool selected = selectedIndex == index;
          return Expanded(
            child: InkWell(
              onTap: () {
                if (routes[index] != currentRoute) {
                  Get.offNamed(routes[index]);
                }
              },
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacing4.w,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      icons[index],
                      color: selected
                          ? AppColors.primary
                          : AppColors.navInactive,
                      size: AppDimensions.icon20.sp,
                    ),
                    SizedBox(height: AppDimensions.spacing4.h),
                    Text(
                      labels[index],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: selected
                            ? AppColors.primary
                            : AppColors.navInactive,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  String _selectedRoute(String route) {
    return route;
  }
}
