part of 'booking_controller.dart';

extension BookingControllerData on BookingController {
  /// Loads the data needed for the current booking route.
  Future<void> loadInitialDataForRoute() async {
    switch (Get.currentRoute) {
      case AppRoutes.bookings:
        await loadBookingHistory();
        return;
      case AppRoutes.confirmed:
      case AppRoutes.tracking:
      case AppRoutes.review:
        if (bookings.isEmpty) {
          await loadBookingHistory();
        } else {
          _syncInitialSelections();
        }
        return;
      default:
        await loadFlowData();
    }
  }

  /// Loads the shared booking-step data.
  Future<void> loadFlowData({bool forceRefresh = false}) async {
    if (!forceRefresh && _hasLoadedFlowData) {
      _syncInitialSelections();
      return;
    }
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final List<dynamic> results =
          await Future.wait<dynamic>(<Future<dynamic>>[
            _bookingRepository.getPackages(),
            _bookingRepository.getLocations(),
            _bookingRepository.getTimeSlots(),
            _bookingRepository.getPaymentMethods(),
            _profileRepository.getVehicles(),
          ]);
      packages.assignAll(results[0] as List<PackageModel>);
      locations.assignAll(results[1] as List<LocationModel>);
      timeSlots.assignAll(results[2] as List<TimeSlotModel>);
      paymentMethods.assignAll(results[3] as List<PaymentMethodModel>);
      vehicles.assignAll(results[4] as List<VehicleModel>);
      _hasLoadedFlowData = true;
      _syncInitialSelections();
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to load the booking flow.',
        error: error,
        stackTrace: stackTrace,
      );
      errorMessage.value = AppStrings.genericError;
    } finally {
      isLoading.value = false;
    }
  }

  /// Loads the user booking history.
  Future<void> loadBookingHistory({bool forceRefresh = false}) async {
    if (!forceRefresh && _hasLoadedBookingHistory) {
      _syncInitialSelections();
      return;
    }
    try {
      isLoading.value = true;
      errorMessage.value = '';
      bookings.assignAll(await _bookingRepository.getBookings());
      _hasLoadedBookingHistory = true;
      _syncInitialSelections();
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to load bookings.',
        error: error,
        stackTrace: stackTrace,
      );
      errorMessage.value = AppStrings.genericError;
    } finally {
      isLoading.value = false;
    }
  }

  /// Reloads the saved vehicles used by the booking flow.
  Future<void> loadSavedVehicles({bool forceRefresh = false}) async {
    if (!forceRefresh && vehicles.isNotEmpty) {
      _syncInitialSelections();
      return;
    }
    try {
      isLoading.value = true;
      errorMessage.value = '';
      vehicles.assignAll(await _profileRepository.getVehicles());
      _syncInitialSelections();
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to load saved vehicles.',
        error: error,
        stackTrace: stackTrace,
      );
      errorMessage.value = AppStrings.genericError;
    } finally {
      isLoading.value = false;
    }
  }

  /// Opens the booking history after refreshing it.
  Future<void> openBookings() async {
    Get.offAllNamed(AppRoutes.bookings);
  }
}
