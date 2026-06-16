import 'dart:async';

import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/services/location_service.dart';
import 'package:carwash/app/core/utils/booking_schedule_parser.dart';
import 'package:carwash/app/data/models/booking_model.dart';
import 'package:carwash/app/data/models/live_location_model.dart';
import 'package:carwash/app/data/models/route_snapshot_model.dart';
import 'package:carwash/app/modules/booking/controllers/booking_controller.dart';
import 'package:carwash/app/widgets/app_snackbar.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart' as latlong;

part 'tracking_controller_camera.dart';
part 'tracking_controller_navigation.dart';

class TrackingController extends GetxController {
  TrackingController(this._bookingController, this._locationService);

  final BookingController _bookingController;
  final LocationService _locationService;
  final MapController mapController = MapController();
  final RxList<latlong.LatLng> routePoints = <latlong.LatLng>[].obs;
  final RxList<latlong.LatLng> cameraFitPoints = <latlong.LatLng>[].obs;
  final Rxn<latlong.LatLng> currentPoint = Rxn<latlong.LatLng>();
  final Rxn<latlong.LatLng> mapCenter = Rxn<latlong.LatLng>();
  final Rxn<RouteSnapshotModel> activeRoute = Rxn<RouteSnapshotModel>();
  final RxDouble remainingDistanceMeters = 0.0.obs;
  final RxDouble remainingDurationSeconds = 0.0.obs;
  final RxDouble vehicleHeadingDegrees = 0.0.obs;
  final RxBool isLoadingRoute = false.obs;
  final RxBool isAutoFollowEnabled = false.obs;
  final RxBool isDirectionActive = false.obs;
  final RxBool isStartingDirection = false.obs;
  StreamSubscription<LiveLocationModel>? _liveTrackingSubscription;

  BookingModel? get booking {
    return _bookingController.activeBooking ??
        _bookingController.bookings.firstWhereOrNull((BookingModel _) => true);
  }

  latlong.LatLng? get destinationPoint {
    final BookingModel? activeBooking = booking;
    if (activeBooking?.latitude == null || activeBooking?.longitude == null) {
      return null;
    }
    return latlong.LatLng(activeBooking!.latitude!, activeBooking.longitude!);
  }

  String get destinationLabel =>
      booking?.address ?? AppStrings.locationUnavailable;
  String get distanceCountdownLabel =>
      _formatDistanceLabel(remainingDistanceMeters.value);
  String get etaCountdownLabel =>
      _formatEtaLabel(remainingDurationSeconds.value);
  bool get isAutoFollowPaused =>
      isDirectionActive.value && !isAutoFollowEnabled.value;

  bool get isBookingExpired {
    final BookingModel? activeBooking = booking;
    if (activeBooking == null) {
      return false;
    }
    return BookingScheduleParser.isExpired(activeBooking.schedule);
  }

  @override
  /// Loads the active booking tracking state.
  void onInit() {
    super.onInit();
    loadTracking();
  }

  /// Reloads the current location and booking route polyline.
  Future<void> loadTracking() async {
    await _stopDirectionTracking();
    await _bookingController.loadBookingHistory();
    activeRoute.value = null;
    routePoints.clear();
    cameraFitPoints.clear();
    currentPoint.value = null;
    remainingDistanceMeters.value = 0;
    remainingDurationSeconds.value = 0;
    vehicleHeadingDegrees.value = 0;
    mapCenter.value = destinationPoint;
    final latlong.LatLng? destination = destinationPoint;
    if (booking == null || destination == null || isBookingExpired) {
      return;
    }
    await _refreshTrackingState(destination: destination, followVehicle: false);
  }

  /// Starts live direction tracking from the current device location.
  Future<void> startDirection() async {
    if (isDirectionActive.value || destinationPoint == null) {
      return;
    }
    final latlong.LatLng destination = destinationPoint!;
    isStartingDirection.value = true;
    try {
      final bool didSync = await _refreshTrackingState(
        destination: destination,
        followVehicle: true,
      );
      if (!didSync) {
        AppSnackbar.error(
          _locationService.errorMessage.value.isEmpty
              ? AppStrings.locationUnavailable
              : _locationService.errorMessage.value,
        );
        return;
      }
      isDirectionActive.value = true;
      _liveTrackingSubscription = _locationService.trackLiveLocation().listen((
        LiveLocationModel location,
      ) async {
        await _syncLivePosition(location: location, destination: destination);
      });
    } finally {
      isStartingDirection.value = false;
    }
  }

  /// Opens the booking history screen.
  void openBookings() {
    _bookingController.openBookings();
  }

  @override
  /// Disposes the live direction resources.
  void onClose() {
    _liveTrackingSubscription?.cancel();
    mapController.dispose();
    super.onClose();
  }
}
