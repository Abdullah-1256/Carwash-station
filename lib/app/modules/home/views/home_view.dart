import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/modules/home/controllers/home_controller.dart';
import 'package:carwash/app/modules/home/views/widgets/home_banner_card.dart';
import 'package:carwash/app/modules/home/views/widgets/home_bottom_nav_bar.dart';
import 'package:carwash/app/modules/home/views/widgets/home_nearby_stations_section.dart';
import 'package:carwash/app/modules/home/views/widgets/home_top_bar.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_error_state.dart';
import 'package:carwash/app/widgets/app_loader.dart';
import 'package:carwash/app/widgets/responsive_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  /// Builds the main home dashboard.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const HomeBottomNavBar(currentRoute: AppRoutes.home),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const AppLoader();
          }
          if (controller.errorMessage.isNotEmpty) {
            return AppErrorState(
              message: controller.errorMessage.value,
              onRetry: () => controller.loadHomeData(forceRefresh: true),
            );
          }
          return ResponsiveBuilder(
            mobile: _buildScrollableLayout(context),
            tablet: _buildScrollableLayout(context, constrained: true),
            desktop: _buildScrollableLayout(context, constrained: true),
          );
        }),
      ),
    );
  }

  Widget _buildScrollableLayout(
    BuildContext context, {
    bool constrained = false,
  }) {
    final Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _buildTopBar(),
        SizedBox(height: context.responsiveSpacing(AppDimensions.spacing24)),
        _buildOverviewSection(),
        SizedBox(height: context.responsiveSpacing(AppDimensions.spacing24)),
        _buildStationsSection(),
      ],
    );
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => controller.loadHomeData(forceRefresh: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: context.responsivePadding,
        child: constrained
            ? ResponsiveContainer(padding: EdgeInsets.zero, child: content)
            : content,
      ),
    );
  }

  Widget _buildTopBar() {
    return HomeTopBar(
      greeting: controller.greeting.value,
      locationLabel: controller.locationLabel.value,
      isFetchingLocation: controller.isFetchingLocation.value,
      notificationCount: controller.notificationCount.value,
      onRefreshLocation: () => controller.fetchLiveLocation(forceRefresh: true),
    );
  }

  Widget _buildOverviewSection() {
    return HomeBannerCard(
      title: controller.bannerTitle,
      subtitle: controller.bannerSubtitle,
      onTap: controller.openSelectService,
    );
  }

  Widget _buildStationsSection() {
    return HomeNearbyStationsSection(
      stations: controller.nearbyStations.toList(growable: false),
      isLoading: controller.isLoadingStations.value,
      message: controller.nearbyStationsMessage,
      hasResolvedLocation: controller.hasResolvedLocation,
      onRefreshLocation: () => controller.fetchLiveLocation(forceRefresh: true),
      onExplore: controller.openExplore,
      onBookStation: controller.openStationBooking,
    );
  }
}
