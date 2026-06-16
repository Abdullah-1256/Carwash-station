part of 'booking_location_controller.dart';

extension BookingLocationControllerHelpers on BookingLocationController {
  /// Restores the selected location when the user reopens the screen.
  Future<void> restoreSelectedLocation() async {
    final LocationModel? location = bookingController.locations
        .firstWhereOrNull(
          (LocationModel item) =>
              item.id == bookingController.selectedLocationId.value,
        );
    final double? latitude = location?.latitude;
    final double? longitude = location?.longitude;
    if (location == null || latitude == null || longitude == null) {
      syncLocationOptions();
      return;
    }
    searchController.text = location.subtitle.isEmpty
        ? location.title
        : location.subtitle;
    await setMapSelection(
      point: latlong.LatLng(latitude, longitude),
      label: searchController.text,
      selectLocationId: location.id,
      syncCustomLocation: location.id == 'custom-location',
    );
  }

  /// Applies a searched or reverse-geocoded address to the map state.
  Future<void> applyLookupResult(
    AddressLookupModel result, {
    latlong.LatLng? point,
  }) {
    return setMapSelection(
      point: point ?? latlong.LatLng(result.latitude, result.longitude),
      label: result.fullAddress,
      selectLocationId: 'custom-location',
      syncCustomLocation: true,
    );
  }

  /// Syncs the current-location option into the booking choices.
  Future<void> syncCurrentLocation(
    LiveLocationModel location, {
    bool select = false,
  }) async {
    bookingController.upsertLocation(
      LocationModel(
        id: 'come-to-me',
        title: AppStrings.comeToMe,
        subtitle: location.label,
        isSelected: select,
        kind: 'delivery',
        latitude: location.latitude,
        longitude: location.longitude,
      ),
      select: select,
    );
    syncLocationOptions();
  }

  /// Updates the selected point, route line, and nearby service stations.
  Future<void> setMapSelection({
    required latlong.LatLng point,
    required String label,
    required String selectLocationId,
    required bool syncCustomLocation,
  }) async {
    selectedPoint.value = point;
    searchController.text = label;
    moveMap(point.latitude, point.longitude);
    if (syncCustomLocation) {
      final String title = label.split(',').first.trim();
      bookingController.upsertLocation(
        LocationModel(
          id: 'custom-location',
          title: title.isEmpty ? AppStrings.currentLocation : title,
          subtitle: label,
          isSelected: selectLocationId == 'custom-location',
          kind: 'delivery',
          latitude: point.latitude,
          longitude: point.longitude,
        ),
        select: selectLocationId == 'custom-location',
      );
    } else if (selectLocationId.isNotEmpty) {
      bookingController.selectLocation(selectLocationId);
    }
    await refreshNearbyStations(point);
    await refreshRoute(point);
    syncLocationOptions();
  }

  /// Loads nearby service stations around the selected point.
  Future<void> refreshNearbyStations(latlong.LatLng point) async {
    try {
      isFetchingStations.value = true;
      nearbyStations.assignAll(
        await _locationService.fetchNearbyServiceStations(
          latitude: point.latitude,
          longitude: point.longitude,
          radiusMeters: 3000,
        ),
      );
    } finally {
      isFetchingStations.value = false;
    }
  }

  /// Loads a route line from the current location to the selected point.
  Future<void> refreshRoute(latlong.LatLng destination) async {
    final latlong.LatLng? currentPoint = await _locationService
        .resolveCurrentPoint();
    if (currentPoint == null) {
      routePoints.clear();
      return;
    }
    routePoints.assignAll(
      await _locationService.fetchRoutePolyline(
        from: currentPoint,
        to: destination,
      ),
    );
  }

  /// Rebuilds the visible location options with the latest dynamic results.
  void syncLocationOptions() {
    final Set<String> hiddenIds = <String>{'come-to-me', 'custom-location'};
    final List<LocationModel> baseLocations = bookingController.locations.where(
      (LocationModel item) {
        return !hiddenIds.contains(item.id) &&
            !item.id.startsWith('station-') &&
            item.kind != 'garage';
      },
    ).toList();
    final List<LocationModel> dynamicLocations = <LocationModel>[
      if (_currentLocationOption != null) _currentLocationOption!,
      if (_customLocationOption != null) _customLocationOption!,
      ...nearbyStations.map(_stationLocation),
    ];
    bookingController.locations.assignAll(<LocationModel>[
      ...dynamicLocations,
      ...baseLocations,
    ]);
    if (bookingController.selectedLocationId.value.isNotEmpty) {
      bookingController.selectLocation(
        bookingController.selectedLocationId.value,
      );
    }
  }

  /// Moves the booking map to the provided coordinates.
  void moveMap(double latitude, double longitude) {
    final latlong.LatLng center = latlong.LatLng(latitude, longitude);
    mapCenter.value = center;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      mapController.move(center, 16);
    });
  }

  LocationModel? get _currentLocationOption {
    return bookingController.locations.firstWhereOrNull(
      (LocationModel item) => item.id == 'come-to-me',
    );
  }

  LocationModel? get _customLocationOption {
    return bookingController.locations.firstWhereOrNull(
      (LocationModel item) => item.id == 'custom-location',
    );
  }

  LocationModel _stationLocation(ServiceStationModel station) {
    final bool isSelected =
        bookingController.selectedLocationId.value == 'station-${station.id}';
    return LocationModel(
      id: 'station-${station.id}',
      title: station.name,
      subtitle: _stationSubtitle(station),
      isSelected: isSelected,
      kind: 'garage',
      latitude: station.latitude,
      longitude: station.longitude,
    );
  }

  String _stationSubtitle(ServiceStationModel station) {
    final List<String> parts = <String>[
      station.address,
      station.distanceLabel,
    ].where((String value) => value.trim().isNotEmpty).toList();
    return parts.join(' • ');
  }
}
