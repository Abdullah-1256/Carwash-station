import 'dart:async';

import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/constants/location_strings.dart';
import 'package:carwash/app/core/services/auth_service.dart';
import 'package:carwash/app/core/services/location_service.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/core/utils/service_station_booking_arguments.dart';
import 'package:carwash/app/data/models/live_location_model.dart';
import 'package:carwash/app/data/models/reward_summary_model.dart';
import 'package:carwash/app/data/models/service_station_model.dart';
import 'package:carwash/app/data/repositories/booking_repository.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:get/get.dart';

part 'home_controller_actions.dart';
part 'home_controller_stations.dart';

class HomeController extends GetxController {
  HomeController(this._bookingRepository);

  final IBookingRepository _bookingRepository;
  final AuthService _authService = Get.find<AuthService>();
  final LocationService _locationService = Get.find<LocationService>();
  final RxList<ServiceStationModel> nearbyStations =
      <ServiceStationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isFetchingLocation = false.obs;
  final RxBool isLoadingStations = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString greeting = AppStrings.goodMorning.obs;
  final RxString locationLabel = LocationStrings.tapToSetLocation.obs;
  final RxInt notificationCount = 0.obs;
  final RxInt rewardPoints = 0.obs;
  final RxInt pointsToNextTier = 0.obs;
  final RxInt completedBookings = 0.obs;
  final RxInt upcomingCount = 0.obs;
  final RxDouble totalSpent = 0.0.obs;
  final RxString nextBookingSchedule = ''.obs;
  final RxString nextBookingAddress = ''.obs;
  final RxBool isMapView = false.obs;
  bool _hasLoadedHomeData = false;
  bool _hasLoadedRewards = false;
  bool _hasLoadedNearbyStations = false;

  String get bannerTitle {
    return nextBookingSchedule.value.isEmpty
        ? AppStrings.homeBannerTitle
        : AppStrings.upcomingWashes;
  }

  String get bannerSubtitle {
    if (nextBookingSchedule.value.isNotEmpty) {
      return '${nextBookingSchedule.value} • ${nextBookingAddress.value}';
    }
    return AppStrings.rewardsSubtitle;
  }

  bool get hasResolvedLocation {
    return _locationService.currentLocation.value != null;
  }

  String get nearbyStationsMessage {
    final String locationError = _locationService.errorMessage.value;
    if (!hasResolvedLocation) {
      return locationError.isNotEmpty
          ? locationError
          : LocationStrings.tapToSetLocation;
    }
    return LocationStrings.noNearbyServiceStations;
  }

  @override
  /// Loads the home data when the controller initializes.
  void onInit() {
    super.onInit();
    greeting.value = Helpers.greetingByHour(_userName);
    loadHomeData();
  }

  /// Loads only the APIs required by the home screen.
  Future<void> loadHomeData({bool forceRefresh = false}) async {
    if (!forceRefresh && _hasLoadedHomeData) {
      return;
    }
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final LiveLocationModel? location =
          _locationService.currentLocation.value;
      if (location == null) {
        await fetchLiveLocation(
          forceRefresh: true,
          refreshNearbyStations: false,
        );
      } else {
        locationLabel.value = location.label;
      }
      await loadRewards(forceRefresh: forceRefresh);
      final LiveLocationModel? newLocation =
          _locationService.currentLocation.value;
      if (newLocation != null) {
        unawaited(loadNearbyStations(forceRefresh: forceRefresh));
      } else {
        nearbyStations.clear();
        _hasLoadedNearbyStations = false;
      }
      _hasLoadedHomeData = true;
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to load home data.',
        error: error,
        stackTrace: stackTrace,
      );
      errorMessage.value = AppStrings.genericError;
    } finally {
      isLoading.value = false;
    }
  }

  /// Loads the rewards summary shown on home and rewards screens.
  Future<void> loadRewards({bool forceRefresh = false}) async {
    if (!forceRefresh && _hasLoadedRewards) {
      return;
    }
    try {
      final RewardSummaryModel summary = await _bookingRepository
          .getRewardSummary();
      _applyRewardSummary(summary);
      _hasLoadedRewards = true;
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to load rewards.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Opens the booking package selection flow.
  void openSelectService() => Get.toNamed(AppRoutes.selectService);

  /// Fetches the device location shown on the home header.
  Future<void> fetchLiveLocation({
    bool forceRefresh = false,
    bool refreshNearbyStations = true,
  }) async {
    try {
      isFetchingLocation.value = true;
      final LiveLocationModel? location = await _locationService
          .fetchCurrentLocation(forceRefresh: forceRefresh);
      final String fallback = _locationService.errorMessage.value;
      locationLabel.value =
          location?.label ??
          (fallback.isEmpty ? LocationStrings.tapToSetLocation : fallback);
      if (location != null && refreshNearbyStations) {
        await loadNearbyStations(forceRefresh: true);
      } else {
        nearbyStations.clear();
        _hasLoadedNearbyStations = false;
      }
    } finally {
      isFetchingLocation.value = false;
    }
  }

  /// Switches between bottom navigation destinations.
  void openNavIndex(int index) {
    final List<String> routes = _authService.isAdmin
        ? <String>[
            AppRoutes.home,
            AppRoutes.explore,
            AppRoutes.bookings,
            AppRoutes.adminDashboard,
            AppRoutes.profile,
          ]
        : <String>[
            AppRoutes.home,
            AppRoutes.explore,
            AppRoutes.bookings,
            AppRoutes.rewards,
            AppRoutes.profile,
          ];
    Get.offNamed(routes[index]);
  }

  /// Toggles between map and list view in explore.
  void toggleView() => isMapView.toggle();

  void _applyRewardSummary(RewardSummaryModel summary) {
    notificationCount.value = summary.notificationCount;
    rewardPoints.value = summary.rewardPoints;
    pointsToNextTier.value = summary.pointsToNextTier;
    completedBookings.value = summary.completedBookings;
    upcomingCount.value = summary.upcomingCount;
    totalSpent.value = summary.totalSpent;
    nextBookingSchedule.value = summary.nextSchedule;
    nextBookingAddress.value = summary.nextAddress;
  }

  String get _userName {
    return _authService.currentUser.value?.name ?? AppStrings.guestName;
  }
}
