part of 'explore_controller.dart';

extension ExploreControllerActions on ExploreController {
  /// Loads the initial nearby service stations for the explore screen.
  Future<void> initializeExplore() async {
    final latlong.LatLng? current = currentPoint;
    if (current != null) {
      await _loadNearbyStations(center: current);
      return;
    }
    await useCurrentLocation();
  }

  /// Searches the map using the shared location service.
  Future<void> searchLocation(String query) async {
    final String trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      return;
    }
    try {
      isSearchingLocation.value = true;
      final LiveLocationModel? result = await _locationService.searchLocation(
        trimmedQuery,
      );
      if (result == null) {
        return;
      }
      await _loadNearbyStations(
        center: latlong.LatLng(result.latitude, result.longitude),
      );
    } finally {
      isSearchingLocation.value = false;
    }
  }

  /// Fetches the current location only when the user explicitly requests it.
  Future<void> useCurrentLocation() async {
    try {
      isSearchingLocation.value = true;
      final LiveLocationModel? result = await _locationService
          .fetchCurrentLocation(forceRefresh: true);
      if (result == null) {
        return;
      }
      await _loadNearbyStations(
        center: latlong.LatLng(result.latitude, result.longitude),
      );
    } finally {
      isSearchingLocation.value = false;
    }
  }

  /// Previews the selected station route on the explore map.
  Future<void> previewStationRoute(ServiceStationModel station) async {
    homeController.isMapView.value = true;
    await selectStation(station);
  }

  /// Selects a station and refreshes the route from the user location.
  Future<void> selectStation(ServiceStationModel station) async {
    selectedStation.value = station;
    final latlong.LatLng point = latlong.LatLng(
      station.latitude,
      station.longitude,
    );
    await _refreshRoute(point);
    _moveMap(_routeCenter(point));
  }

  /// Opens the booking flow with the selected explore station pre-filled.
  Future<void> openBooking(ServiceStationModel station) async {
    selectedStation.value = station;
    Get.toNamed(
      AppRoutes.selectService,
      arguments: ServiceStationBookingArguments.fromStation(station),
    );
  }

  Future<void> _loadNearbyStations({required latlong.LatLng center}) async {
    try {
      isLoadingStations.value = true;
      searchController.text = _searchLabel(center);
      nearbyStations.assignAll(
        await _locationService.fetchNearbyServiceStations(
          latitude: center.latitude,
          longitude: center.longitude,
          radiusMeters: ExploreController._stationRadiusMeters,
        ),
      );
      if (nearbyStations.isEmpty) {
        selectedStation.value = null;
        routePoints.clear();
        _moveMap(center);
        return;
      }
      final ServiceStationModel station = _selectedOrNearestStation();
      await selectStation(station);
    } finally {
      isLoadingStations.value = false;
    }
  }

  Future<void> _refreshRoute(latlong.LatLng destination) async {
    final latlong.LatLng? current = await _locationService
        .resolveCurrentPoint();
    if (current == null) {
      routePoints.clear();
      return;
    }
    routePoints.assignAll(
      await _locationService.fetchRoutePolyline(from: current, to: destination),
    );
  }

  ServiceStationModel _selectedOrNearestStation() {
    final String? selectedId = selectedStation.value?.id;
    return nearbyStations.firstWhereOrNull((ServiceStationModel station) {
          return station.id == selectedId;
        }) ??
        nearbyStations.first;
  }

  latlong.LatLng _routeCenter(latlong.LatLng destination) {
    final latlong.LatLng? current = currentPoint;
    if (current == null) {
      return destination;
    }
    return latlong.LatLng(
      (current.latitude + destination.latitude) / 2,
      (current.longitude + destination.longitude) / 2,
    );
  }

  void _moveMap(latlong.LatLng center) {
    mapCenter.value = center;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      mapController.move(center, 14);
    });
  }

  String _searchLabel(latlong.LatLng center) {
    final LiveLocationModel? current = _locationService.currentLocation.value;
    if (current == null) {
      return '${center.latitude.toStringAsFixed(4)}, '
          '${center.longitude.toStringAsFixed(4)}';
    }
    final bool matchesCurrent =
        current.latitude == center.latitude &&
        current.longitude == center.longitude;
    if (matchesCurrent) {
      return current.label;
    }
    return '${center.latitude.toStringAsFixed(4)}, '
        '${center.longitude.toStringAsFixed(4)}';
  }
}
