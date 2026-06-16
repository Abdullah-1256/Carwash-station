part of 'home_controller.dart';

extension HomeControllerStations on HomeController {
  /// Loads nearby OpenStreet service stations for the home screen.
  Future<void> loadNearbyStations({bool forceRefresh = false}) async {
    if (!forceRefresh && _hasLoadedNearbyStations) {
      return;
    }
    try {
      isLoadingStations.value = true;
      final LiveLocationModel? location =
          _locationService.currentLocation.value;
      if (location == null) {
        nearbyStations.clear();
        _hasLoadedNearbyStations = false;
        return;
      }
      nearbyStations.assignAll(
        await _locationService
            .fetchNearbyServiceStations(
              latitude: location.latitude,
              longitude: location.longitude,
              radiusMeters: 3000,
            ),
      );
      _hasLoadedNearbyStations = true;
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to load nearby service stations.',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      isLoadingStations.value = false;
    }
  }
}
