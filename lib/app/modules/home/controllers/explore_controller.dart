import 'package:carwash/app/core/services/location_service.dart';
import 'package:carwash/app/core/utils/service_station_booking_arguments.dart';
import 'package:carwash/app/data/models/live_location_model.dart';
import 'package:carwash/app/data/models/service_station_model.dart';
import 'package:carwash/app/modules/home/controllers/home_controller.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart' as latlong;

part 'explore_controller_actions.dart';

class ExploreController extends GetxController {
  static const int _stationRadiusMeters = 3000;
  final HomeController homeController = Get.find<HomeController>();
  final LocationService _locationService = Get.find<LocationService>();
  final MapController mapController = MapController();
  final TextEditingController searchController = TextEditingController();
  final RxBool isSearchingLocation = false.obs;
  final RxBool isLoadingStations = false.obs;
  final Rxn<latlong.LatLng> mapCenter = Rxn<latlong.LatLng>();
  final Rxn<ServiceStationModel> selectedStation = Rxn<ServiceStationModel>();
  final RxList<ServiceStationModel> nearbyStations =
      <ServiceStationModel>[].obs;
  final RxList<latlong.LatLng> routePoints = <latlong.LatLng>[].obs;

  /// Returns the current-location marker when the user fetched it.
  latlong.LatLng? get currentPoint {
    final LiveLocationModel? location = _locationService.currentLocation.value;
    if (location == null) {
      return null;
    }
    return latlong.LatLng(location.latitude, location.longitude);
  }

  /// Returns the currently selected service-station marker point.
  latlong.LatLng? get selectedStationPoint {
    final ServiceStationModel? station = selectedStation.value;
    if (station == null) {
      return null;
    }
    return latlong.LatLng(station.latitude, station.longitude);
  }

  /// Returns the visible station markers rendered on the map.
  List<latlong.LatLng> get stationPoints {
    return nearbyStations.map((ServiceStationModel station) {
      return latlong.LatLng(station.latitude, station.longitude);
    }).toList();
  }

  @override
  /// Loads explore data from the user's current location.
  void onInit() {
    super.onInit();
    initializeExplore();
  }

  @override
  /// Disposes the map search inputs.
  void onClose() {
    mapController.dispose();
    searchController.dispose();
    super.onClose();
  }
}
