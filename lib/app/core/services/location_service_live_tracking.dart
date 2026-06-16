part of 'location_service.dart';

extension LocationServiceLiveTracking on LocationService {
  /// Streams live device locations for active direction tracking.
  Stream<LiveLocationModel> trackLiveLocation({
    int distanceFilter = 10,
  }) async* {
    final bool canReadLocation = await _ensurePermission();
    if (!canReadLocation) {
      return;
    }
    yield* Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilter,
      ),
    ).map((Position position) {
      final LiveLocationModel location = LiveLocationModel(
        latitude: position.latitude,
        longitude: position.longitude,
        label:
            currentLocation.value?.label ??
            _formatLabel(position.latitude, position.longitude),
        accuracy: position.accuracy,
        heading: position.heading,
        capturedAt: DateTime.now(),
      );
      currentLocation.value = location;
      return location;
    });
  }
}
