import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/constants/location_strings.dart';
import 'package:carwash/app/data/models/service_station_model.dart';
import 'package:carwash/app/modules/home/views/widgets/explore_station_card.dart';
import 'package:carwash/app/modules/home/views/widgets/home_section_header.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:carwash/app/widgets/app_empty_state.dart';
import 'package:carwash/app/widgets/app_loader.dart';
import 'package:carwash/app/widgets/responsive_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeNearbyStationsSection extends StatelessWidget {
  const HomeNearbyStationsSection({
    required this.stations,
    required this.isLoading,
    required this.message,
    required this.hasResolvedLocation,
    required this.onRefreshLocation,
    required this.onExplore,
    required this.onBookStation,
    super.key,
  });

  final List<ServiceStationModel> stations;
  final bool isLoading;
  final String message;
  final bool hasResolvedLocation;
  final VoidCallback onRefreshLocation;
  final VoidCallback onExplore;
  final ValueChanged<ServiceStationModel> onBookStation;

  static const int _previewStationCount = 4;

  List<ServiceStationModel> get _previewStations {
    return stations.take(_previewStationCount).toList(growable: false);
  }

  bool get _hasSeeMoreCard => stations.length > _previewStationCount;

  /// Builds the nearby service station preview shown on the home screen.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        HomeSectionHeader(
          title: LocationStrings.nearbyServiceStations,
          action: AppStrings.explore,
          onActionTap: onExplore,
        ),
        SizedBox(height: AppDimensions.spacing16.h),
        if (isLoading && stations.isEmpty)
          SizedBox(height: 120.h, child: const AppLoader())
        else if (stations.isEmpty)
          AppEmptyState(
            title: LocationStrings.nearbyServiceStations,
            subtitle: message,
            buttonLabel: hasResolvedLocation
                ? null
                : LocationStrings.useMyLocation,
            onTap: hasResolvedLocation ? null : onRefreshLocation,
          )
        else if (context.isMobile)
          _buildMobileStations()
        else
          _buildStationGrid(context),
      ],
    );
  }

  Widget _buildMobileStations() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final List<ServiceStationModel> previewStations = _previewStations;
        final double cardWidth = _resolveMobileStationCardWidth(
          constraints.maxWidth,
        );
        final int itemCount =
            previewStations.length + (_hasSeeMoreCard ? 1 : 0);
        return SizedBox(
          height: 228.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: itemCount,
            itemBuilder: (BuildContext context, int index) {
              return Padding(
                padding: EdgeInsets.only(
                  right: index == itemCount - 1 ? 0 : AppDimensions.spacing12.w,
                ),
                child: SizedBox(
                  width: cardWidth,
                  child: index < previewStations.length
                      ? _stationCard(previewStations[index])
                      : _seeMoreCard(context),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildStationGrid(BuildContext context) {
    final List<ServiceStationModel> previewStations = _previewStations;
    final int itemCount = previewStations.length + (_hasSeeMoreCard ? 1 : 0);
    return GridView.builder(
      shrinkWrap: true,
      itemCount: itemCount,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: context.isDesktop ? 3 : 2,
        crossAxisSpacing: AppDimensions.spacing12.w,
        mainAxisSpacing: AppDimensions.spacing12.h,
        mainAxisExtent: context.isDesktop ? 222.h : 214.h,
      ),
      itemBuilder: (BuildContext context, int index) {
        if (index < previewStations.length) {
          return _stationCard(previewStations[index]);
        }
        return _seeMoreCard(context);
      },
    );
  }

  Widget _stationCard(ServiceStationModel station) {
    return ExploreStationCard(
      station: station,
      isSelected: false,
      onTap: () => onBookStation(station),
      onBook: () => onBookStation(station),
    );
  }

  Widget _seeMoreCard(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onExplore,
        borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
        child: Container(
          padding: EdgeInsets.all(AppDimensions.spacing16.w),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: AppDimensions.spacing48.w,
                height: AppDimensions.spacing48.w,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
                ),
                child: Icon(
                  Icons.travel_explore_rounded,
                  color: AppColors.primary,
                  size: AppDimensions.icon24.sp,
                ),
              ),
              SizedBox(height: AppDimensions.spacing16.h),
              Text(
                AppStrings.seeMore,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: AppDimensions.spacing6.h),
              Text(
                LocationStrings.viewAllNearbyStations,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Spacer(),
              AppButton(
                label: AppStrings.explore,
                variant: ButtonVariant.outline,
                icon: Icons.arrow_forward_rounded,
                onTap: onExplore,
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _resolveMobileStationCardWidth(double maxWidth) {
    return (maxWidth * 0.76).clamp(220.0, 280.0).toDouble();
  }
}
