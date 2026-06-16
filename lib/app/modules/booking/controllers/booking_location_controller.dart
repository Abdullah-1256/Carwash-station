import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/constants/location_strings.dart';
import 'package:carwash/app/core/services/location_service.dart';
import 'package:carwash/app/data/models/address_lookup_model.dart';
import 'package:carwash/app/data/models/live_location_model.dart';
import 'package:carwash/app/data/models/location_model.dart';
import 'package:carwash/app/data/models/service_station_model.dart';
import 'package:carwash/app/modules/booking/controllers/booking_controller.dart';
import 'package:carwash/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart' as latlong;

part 'booking_location_controller_helpers.dart';

class BookingLocationController extends GetxController {
  final BookingController bookingController = Get.find<BookingController>();
  final LocationService _locationService = Get.find<LocationService>();
  final MapController mapController = MapController();
  final TextEditingController searchController = TextEditingController();
  final RxBool isGeocoding = false.obs;
  final RxBool isFetchingCurrentLocation = false.obs;
  final RxBool isFetchingStations = false.obs;
  final Rxn<latlong.LatLng> mapCenter = Rxn<latlong.LatLng>();
  final Rxn<latlong.LatLng> selectedPoint = Rxn<latlong.LatLng>();
  final RxList<ServiceStationModel> nearbyStations =
      <ServiceStationModel>[].obs;
  final RxList<latlong.LatLng> routePoints = <latlong.LatLng>[].obs;

  /// Returns the current location label shown in the location screen.
  String get currentLocationLabel {
    final String label = _locationService.currentLocation.value?.label ?? '';
    if (label.isNotEmpty) {
      return label;
    }
    final String error = _locationService.errorMessage.value;
    return error.isEmpty ? LocationStrings.currentLocationNotSet : error;
  }

  /// Returns the nearby station markers rendered on the map.
  List<latlong.LatLng> get stationPoints {
    return nearbyStations.map((ServiceStationModel station) {
      return latlong.LatLng(station.latitude, station.longitude);
    }).toList();
  }

  /// Returns true when the user has already chosen a point on the map.
  bool get hasSelectedPoint => selectedPoint.value != null;

  /// Returns the current-location marker point when the user fetched it.
  latlong.LatLng? get currentPoint {
    final LiveLocationModel? location = _locationService.currentLocation.value;
    if (location == null) {
      return null;
    }
    return latlong.LatLng(location.latitude, location.longitude);
  }

  @override
  /// Restores a previously selected location without auto-fetching one.
  void onInit() {
    super.onInit();
    restoreSelectedLocation();
  }

  /// Searches an address, moves the map, and selects it for booking.
  Future<void> searchAddress(String query) async {
    final String trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      return;
    }
    try {
      isGeocoding.value = true;
      final AddressLookupModel? result = await _locationService
          .searchAddressLookup(trimmedQuery);
      if (result == null) {
        AppSnackbar.error(AppStrings.locationUnavailable);
        return;
      }
      await applyLookupResult(result);
    } finally {
      isGeocoding.value = false;
    }
  }

  /// Reverse geocodes a tapped map point and selects it for booking.
  Future<void> selectMapPoint(latlong.LatLng point) async {
    try {
      isGeocoding.value = true;
      final AddressLookupModel? result = await _locationService
          .reverseGeocodeLookup(
            latitude: point.latitude,
            longitude: point.longitude,
          );
      if (result == null) {
        AppSnackbar.error(AppStrings.locationUnavailable);
        return;
      }
      await applyLookupResult(result, point: point);
    } finally {
      isGeocoding.value = false;
    }
  }

  /// Fetches the current location only when the user explicitly requests it.
  Future<void> useCurrentLocation() async {
    try {
      isFetchingCurrentLocation.value = true;
      final LiveLocationModel? location = await _locationService
          .fetchCurrentLocation(forceRefresh: true);
      if (location == null) {
        AppSnackbar.error(currentLocationLabel);
        return;
      }
      await syncCurrentLocation(location, select: true);
      searchController.text = location.label;
      await setMapSelection(
        point: latlong.LatLng(location.latitude, location.longitude),
        label: location.label,
        selectLocationId: 'come-to-me',
        syncCustomLocation: false,
      );
    } finally {
      isFetchingCurrentLocation.value = false;
    }
  }

  /// Selects a visible location option and syncs the map to its coordinates.
  Future<void> selectLocationOption(LocationModel location) async {
    bookingController.selectLocation(location.id);
    final double? latitude = location.latitude;
    final double? longitude = location.longitude;
    if (latitude == null || longitude == null) {
      return;
    }
    final String label = location.subtitle.isEmpty
        ? location.title
        : location.subtitle;
    searchController.text = label;
    await setMapSelection(
      point: latlong.LatLng(latitude, longitude),
      label: label,
      selectLocationId: location.id,
      syncCustomLocation: false,
    );
  }

  @override
  /// Disposes the location search inputs.
  void onClose() {
    mapController.dispose();
    searchController.dispose();
    super.onClose();
  }
}
