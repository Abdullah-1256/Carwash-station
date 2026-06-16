part of 'tracking_controller.dart';

extension TrackingControllerNavigation on TrackingController {
  /// Stops live direction tracking and keeps a static route preview.
  Future<void> stopDirection() async {
    await _stopDirectionTracking();
    final latlong.LatLng? destination = destinationPoint;
    if (destination != null) {
      await _refreshTrackingState(
        destination: destination,
        followVehicle: false,
      );
    }
    AppSnackbar.info(AppStrings.navigationStopped);
  }

  /// Re-enables route follow after the user manually moves the map.
  void resumeAutoFollow() {
    final latlong.LatLng? userPoint = currentPoint.value;
    final latlong.LatLng? destination = destinationPoint;
    if (userPoint == null || destination == null) {
      return;
    }
    isAutoFollowEnabled.value = true;
    _syncCamera(
      route:
          activeRoute.value ??
          RouteSnapshotModel(
            points: routePoints.toList(growable: false),
            distanceMeters: remainingDistanceMeters.value,
            durationSeconds: remainingDurationSeconds.value,
          ),
      userPoint: userPoint,
      destination: destination,
      followVehicle: true,
    );
  }

  /// Pauses auto-follow when the user manually pans or zooms the map.
  void handleMapInteraction() {
    if (!isDirectionActive.value || !isAutoFollowEnabled.value) {
      return;
    }
    isAutoFollowEnabled.value = false;
  }

  Future<bool> _refreshTrackingState({
    required latlong.LatLng destination,
    required bool followVehicle,
  }) async {
    isLoadingRoute.value = true;
    isAutoFollowEnabled.value = followVehicle;
    try {
      final LiveLocationModel? liveLocation = await _locationService
          .fetchCurrentLocation(forceRefresh: true);
      if (liveLocation == null) {
        return false;
      }
      await _syncLivePosition(
        location: liveLocation,
        destination: destination,
        followVehicle: followVehicle,
      );
      return true;
    } finally {
      isLoadingRoute.value = false;
    }
  }

  Future<void> _syncLivePosition({
    required LiveLocationModel location,
    required latlong.LatLng destination,
    bool followVehicle = false,
  }) async {
    final latlong.LatLng? previousPoint = currentPoint.value;
    final latlong.LatLng userPoint = latlong.LatLng(
      location.latitude,
      location.longitude,
    );
    vehicleHeadingDegrees.value = resolveHeadingDegrees(
      location: location,
      previousPoint: previousPoint,
    );
    currentPoint.value = userPoint;
    final RouteSnapshotModel route = await _locationService.fetchRoute(
      from: userPoint,
      to: destination,
    );
    activeRoute.value = route;
    routePoints.assignAll(route.points);
    remainingDistanceMeters.value = route.distanceMeters;
    remainingDurationSeconds.value = route.durationSeconds;
    _syncCamera(
      route: route,
      userPoint: userPoint,
      destination: destination,
      followVehicle: followVehicle || isDirectionActive.value,
    );
  }

  Future<void> _stopDirectionTracking() async {
    isDirectionActive.value = false;
    isAutoFollowEnabled.value = false;
    await _liveTrackingSubscription?.cancel();
    _liveTrackingSubscription = null;
  }
}
