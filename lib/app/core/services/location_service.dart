import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/address_lookup_model.dart';
import 'package:carwash/app/data/models/live_location_model.dart';
import 'package:carwash/app/data/models/route_snapshot_model.dart';
import 'package:carwash/app/data/models/service_station_model.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart' hide Response;
import 'package:latlong2/latlong.dart' as latlong;

part 'location_service_lookup.dart';
part 'location_service_live_tracking.dart';
part 'location_service_route_lookup.dart';
part 'location_service_station_lookup.dart';

class LocationService extends GetxService {
  final Rxn<LiveLocationModel> currentLocation = Rxn<LiveLocationModel>();
  final RxBool isFetching = false.obs;
  final RxString errorMessage = ''.obs;
  late final Dio _geoClient;

  /// Initializes the location service singleton.
  Future<LocationService> init() async {
    _geoClient = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: const <String, String>{
          'User-Agent': 'SparkleWash/1.0 (carwash-app)',
        },
      ),
    );
    return this;
  }

  /// Fetches the current device location and stores it for UI use.
  Future<LiveLocationModel?> fetchCurrentLocation({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && currentLocation.value != null) {
      return currentLocation.value;
    }
    try {
      isFetching.value = true;
      errorMessage.value = '';
      final bool canReadLocation = await _ensurePermission();
      if (!canReadLocation) {
        return null;
      }
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      final String label =
          await reverseGeocode(
            latitude: position.latitude,
            longitude: position.longitude,
          ) ??
          _formatLabel(position.latitude, position.longitude);
      final LiveLocationModel location = LiveLocationModel(
        latitude: position.latitude,
        longitude: position.longitude,
        label: label,
        accuracy: position.accuracy,
        heading: position.heading,
        capturedAt: DateTime.now(),
      );
      currentLocation.value = location;
      return location;
    } catch (error, stackTrace) {
      Helpers.logger.w(
        AppStrings.locationFetchFailed,
        error: error,
        stackTrace: stackTrace,
      );
      errorMessage.value = AppStrings.locationUnavailable;
      return null;
    } finally {
      isFetching.value = false;
    }
  }

  /// Searches an address and returns the best matching location.
  Future<LiveLocationModel?> searchLocation(String query) async {
    final AddressLookupModel? result = await searchAddressLookup(query);
    if (result == null) {
      return null;
    }
    return LiveLocationModel(
      latitude: result.latitude,
      longitude: result.longitude,
      label: result.fullAddress,
      accuracy: 0,
      heading: 0,
      capturedAt: DateTime.now(),
    );
  }

  /// Reverse geocodes coordinates into a human-readable address.
  Future<String?> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    final AddressLookupModel? result = await reverseGeocodeLookup(
      latitude: latitude,
      longitude: longitude,
    );
    return result?.fullAddress;
  }

  /// Returns the current map point, fetching the device location when needed.
  Future<latlong.LatLng?> resolveCurrentPoint({
    bool forceRefresh = false,
  }) async {
    final LiveLocationModel? location = await fetchCurrentLocation(
      forceRefresh: forceRefresh,
    );
    if (location == null) {
      return null;
    }
    return latlong.LatLng(location.latitude, location.longitude);
  }

  Future<bool> _ensurePermission() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      errorMessage.value = AppStrings.locationServicesDisabled;
      return false;
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      errorMessage.value = AppStrings.locationPermissionDenied;
      return false;
    }
    return true;
  }

  String _formatLabel(double latitude, double longitude) {
    final String lat = latitude.toStringAsFixed(4);
    final String lng = longitude.toStringAsFixed(4);
    return '${AppStrings.currentLocation} $lat, $lng';
  }
}
