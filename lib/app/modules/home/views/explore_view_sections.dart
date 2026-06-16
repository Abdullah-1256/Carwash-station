part of 'explore_view.dart';

extension ExploreViewSections on ExploreView {
  Widget _buildMap(BuildContext context) {
    return Obx(() {
      final ServiceStationModel? selectedStation =
          controller.selectedStation.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          MapCanvas(
            height: 280,
            controller: controller.mapController,
            initialCenter: controller.mapCenter.value,
            currentPoint: controller.currentPoint,
            routePoints: controller.routePoints.toList(growable: false),
            extraMarkers: _stationMarkers(),
          ),
          SizedBox(height: AppDimensions.spacing16.h),
          Text(
            LocationStrings.nearbyStationsHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          SizedBox(height: AppDimensions.spacing12.h),
          if (selectedStation == null)
            AppEmptyState(
              title: LocationStrings.nearbyServiceStations,
              subtitle: LocationStrings.tapStationMarker,
              buttonLabel: LocationStrings.useMyLocation,
              onTap: controller.useCurrentLocation,
            )
          else
            ExploreStationCard(
              station: selectedStation,
              isSelected: true,
              onTap: () => controller.previewStationRoute(selectedStation),
              onBook: () => controller.openBooking(selectedStation),
            ),
        ],
      );
    });
  }

  Widget _buildList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          LocationStrings.nearbyServiceStations,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        SizedBox(height: AppDimensions.spacing12.h),
        Text(
          LocationStrings.nearbyStationsHint,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        SizedBox(height: AppDimensions.spacing12.h),
        Obx(() {
          if (controller.isLoadingStations.value &&
              controller.nearbyStations.isEmpty) {
            return const AppLoader();
          }
          if (controller.nearbyStations.isEmpty) {
            return AppEmptyState(
              title: LocationStrings.nearbyServiceStations,
              subtitle: controller.currentPoint == null
                  ? controller.homeController.locationLabel.value
                  : LocationStrings.noNearbyServiceStations,
              buttonLabel: LocationStrings.useMyLocation,
              onTap: controller.useCurrentLocation,
            );
          }
          return Column(
            children: controller.nearbyStations.map((
              ServiceStationModel station,
            ) {
              return Padding(
                padding: EdgeInsets.only(bottom: AppDimensions.spacing12.h),
                child: ExploreStationCard(
                  station: station,
                  isSelected:
                      controller.selectedStation.value?.id == station.id,
                  onTap: () => controller.previewStationRoute(station),
                  onBook: () => controller.openBooking(station),
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }

  List<Marker> _stationMarkers() {
    return controller.nearbyStations
        .map((ServiceStationModel station) {
          final bool isSelected =
              controller.selectedStation.value?.id == station.id;
          return Marker(
            point: LatLng(station.latitude, station.longitude),
            width: AppDimensions.spacing56.w,
            height: AppDimensions.spacing56.w,
            child: GestureDetector(
              onTap: () => controller.selectStation(station),
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: isSelected
                      ? AppDimensions.spacing48.w
                      : AppDimensions.spacing40.w,
                  height: isSelected
                      ? AppDimensions.spacing48.w
                      : AppDimensions.spacing40.w,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryDark
                        : AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 2),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: AppDimensions.cardShadowBlur,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.local_car_wash_rounded,
                    color: AppColors.surface,
                    size: isSelected
                        ? AppDimensions.icon24.sp
                        : AppDimensions.icon20.sp,
                  ),
                ),
              ),
            ),
          );
        })
        .toList(growable: false);
  }
}
