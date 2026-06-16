import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/constants/location_strings.dart';
import 'package:carwash/app/data/models/service_station_model.dart';
import 'package:carwash/app/modules/home/controllers/explore_controller.dart';
import 'package:carwash/app/modules/home/views/widgets/home_bottom_nav_bar.dart';
import 'package:carwash/app/modules/home/views/widgets/explore_station_card.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_empty_state.dart';
import 'package:carwash/app/widgets/app_loader.dart';
import 'package:carwash/app/widgets/map_canvas.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

part 'explore_view_sections.dart';

class ExploreView extends GetView<ExploreController> {
  const ExploreView({super.key});

  /// Builds the explore screen with map and nearby service stations.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const HomeBottomNavBar(
        currentRoute: AppRoutes.explore,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppDimensions.spacing20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildSearchBar(context),
              SizedBox(height: AppDimensions.spacing16.h),
              _buildViewToggle(context),
              SizedBox(height: AppDimensions.spacing16.h),
              Obx(
                () => controller.homeController.isMapView.value
                    ? _buildMap(context)
                    : _buildList(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Obx(
            () => TextField(
              controller: controller.searchController,
              decoration: InputDecoration(
                hintText: AppStrings.search,
                prefixIcon: controller.isSearchingLocation.value
                    ? Padding(
                        padding: EdgeInsets.all(AppDimensions.spacing12.w),
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.search_rounded,
                        color: AppColors.textMuted,
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: AppColors.surface,
              ),
              style: Theme.of(context).textTheme.bodyMedium,
              onSubmitted: controller.searchLocation,
            ),
          ),
        ),
        SizedBox(width: AppDimensions.spacing12.w),
        Container(
          width: AppDimensions.buttonHeight.w,
          height: AppDimensions.buttonHeight.w,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
          ),
          child: IconButton(
            onPressed: controller.useCurrentLocation,
            icon: const Icon(Icons.my_location_rounded),
            tooltip: LocationStrings.useMyLocation,
          ),
        ),
      ],
    );
  }

  Widget _buildViewToggle(BuildContext context) {
    return Obx(
      () => Container(
        padding: EdgeInsets.all(AppDimensions.spacing4.w),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radius24.r),
        ),
        child: Row(
          children: <Widget>[
            _toggle(
              context,
              AppStrings.mapView,
              controller.homeController.isMapView.value,
            ),
            _toggle(
              context,
              AppStrings.listView,
              !controller.homeController.isMapView.value,
            ),
          ],
        ),
      ),
    );
  }

  Widget _toggle(BuildContext context, String title, bool active) {
    return Expanded(
      child: GestureDetector(
        onTap: controller.homeController.toggleView,
        child: Container(
          height: 38.h,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimensions.radius24.r),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: active ? AppColors.surface : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
