part of 'appointment_controller.dart';

extension AppointmentControllerHelpers on AppointmentController {
  PaymentMethodModel? get _selectedPaymentMethod {
    return bookingController.paymentMethods.firstWhereOrNull(
      (PaymentMethodModel item) =>
          item.id == bookingController.selectedPaymentId.value,
    );
  }

  TimeSlotModel? get _selectedTimeSlot {
    return bookingController.timeSlots.firstWhereOrNull(
      (TimeSlotModel item) =>
          item.id == bookingController.selectedTimeSlotId.value,
    );
  }

  LocationModel? get _selectedLocation {
    return bookingController.locations.firstWhereOrNull(
      (LocationModel item) =>
          item.id == bookingController.selectedLocationId.value,
    );
  }

  Future<void> _persistSelectedLocation() async {
    final LocationModel? location = _selectedLocation;
    final LiveLocationModel? liveLocation =
        _locationService.currentLocation.value;
    if (location == null) {
      return;
    }
    await _bookingRepository.saveCustomerLocation(
      location.copyWith(
        subtitle: _resolvedAddress(location, liveLocation),
        latitude: _resolvedLatitude(location, liveLocation),
        longitude: _resolvedLongitude(location, liveLocation),
      ),
    );
  }

  Future<void> _refreshHomeState() async {
    if (!Get.isRegistered<HomeController>()) {
      return;
    }
    await Get.find<HomeController>().loadRewards(forceRefresh: true);
  }

  Future<void> _discardUnpaidBooking(
    String bookingId,
    Object paymentError,
    StackTrace paymentStackTrace,
  ) async {
    try {
      await _bookingRepository.deleteBooking(bookingId);
    } catch (error, stackTrace) {
      Helpers.logger.w(
        'Unable to discard unpaid Stripe booking.',
        error: error,
        stackTrace: stackTrace,
      );
      Helpers.logger.w(
        'Original Stripe payment failure.',
        error: paymentError,
        stackTrace: paymentStackTrace,
      );
    }
  }

  String _resolvedAddress(
    LocationModel? location,
    LiveLocationModel? liveLocation,
  ) {
    if (location == null) {
      return liveLocation?.label ?? AppStrings.currentLocation;
    }
    if (location.kind == 'garage') {
      return location.subtitle.isEmpty ? location.title : location.subtitle;
    }
    if (location.subtitle.isNotEmpty) {
      return location.subtitle;
    }
    if (location.title.isNotEmpty) {
      return location.title;
    }
    return liveLocation?.label ?? AppStrings.currentLocation;
  }

  double? _resolvedLatitude(
    LocationModel? location,
    LiveLocationModel? liveLocation,
  ) {
    if (location?.latitude != null) {
      return location!.latitude;
    }
    return liveLocation?.latitude;
  }

  double? _resolvedLongitude(
    LocationModel? location,
    LiveLocationModel? liveLocation,
  ) {
    if (location?.longitude != null) {
      return location!.longitude;
    }
    return liveLocation?.longitude;
  }

  String _errorMessage(Object error) {
    if (error is StateError) {
      return error.message.toString();
    }
    return AppStrings.genericError;
  }
}
