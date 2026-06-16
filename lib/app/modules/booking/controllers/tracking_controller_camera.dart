part of 'tracking_controller.dart';

extension TrackingControllerCamera on TrackingController {
  static const double _directionZoom = 16.8;

  void _syncCamera({
    required RouteSnapshotModel route,
    required latlong.LatLng userPoint,
    required latlong.LatLng destination,
    required bool followVehicle,
  }) {
    if (followVehicle) {
      if (!isAutoFollowEnabled.value) {
        return;
      }
      cameraFitPoints.clear();
      mapController.move(userPoint, _directionZoom);
      return;
    }
    if (isDirectionActive.value && !isAutoFollowEnabled.value) {
      return;
    }
    final List<latlong.LatLng> cameraPoints = route.points.length > 1
        ? route.points
        : <latlong.LatLng>[userPoint, destination];
    cameraFitPoints.assignAll(cameraPoints);
    mapCenter.value = _resolveMapCenter(
      userPoint: userPoint,
      destination: destination,
    );
  }

  double resolveHeadingDegrees({
    required LiveLocationModel location,
    latlong.LatLng? previousPoint,
  }) {
    final double deviceHeading = _normalizeHeading(location.heading);
    if (deviceHeading > 0) {
      return deviceHeading;
    }
    if (previousPoint == null) {
      return vehicleHeadingDegrees.value;
    }
    final double distance = Geolocator.distanceBetween(
      previousPoint.latitude,
      previousPoint.longitude,
      location.latitude,
      location.longitude,
    );
    if (distance < 3) {
      return vehicleHeadingDegrees.value;
    }
    return _normalizeHeading(
      Geolocator.bearingBetween(
        previousPoint.latitude,
        previousPoint.longitude,
        location.latitude,
        location.longitude,
      ),
    );
  }

  latlong.LatLng _resolveMapCenter({
    required latlong.LatLng userPoint,
    required latlong.LatLng destination,
  }) {
    return latlong.LatLng(
      (userPoint.latitude + destination.latitude) / 2,
      (userPoint.longitude + destination.longitude) / 2,
    );
  }

  String _formatDistanceLabel(double distanceMeters) {
    if (distanceMeters >= 1000) {
      return '${(distanceMeters / 1000).toStringAsFixed(1)} '
          '${AppStrings.kilometersUnit}';
    }
    return '${distanceMeters.round()} ${AppStrings.metersUnit}';
  }

  String _formatEtaLabel(double durationSeconds) {
    if (durationSeconds <= 0) {
      return '0 ${AppStrings.minutesUnit}';
    }
    final int minutes = (durationSeconds / 60).ceil();
    return '$minutes ${AppStrings.minutesUnit}';
  }

  double _normalizeHeading(double value) {
    final double normalized = value % 360;
    if (normalized < 0) {
      return normalized + 360;
    }
    return normalized;
  }
}
