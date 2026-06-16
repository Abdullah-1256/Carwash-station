part of 'booking_controller.dart';

extension BookingControllerSelection on BookingController {
  List<LocationModel> _mapLocations(String locationId) {
    return locations.map((LocationModel item) {
      return item.copyWith(isSelected: item.id == locationId);
    }).toList();
  }

  List<TimeSlotModel> _mapTimeSlots(String slotId) {
    return timeSlots.map((TimeSlotModel item) {
      return item.copyWith(isSelected: item.id == slotId);
    }).toList();
  }

  List<PaymentMethodModel> _mapPaymentMethods(String paymentId) {
    return paymentMethods.map((PaymentMethodModel item) {
      return item.copyWith(isSelected: item.id == paymentId);
    }).toList();
  }

  void _openBookingRoute(String route, BookingModel? booking) {
    if (booking != null) {
      selectBooking(booking.id);
    }
    Get.toNamed(route);
  }

  void _syncInitialSelections() {
    _applyRouteArguments();
    if (selectedPackageId.value.isEmpty && packages.isNotEmpty) {
      selectPackage(packages.first.id);
    }
    selectedLocationId.value = _selectedLocationId();
    selectedTimeSlotId.value = _selectedTimeSlotId();
    selectedPaymentId.value = _selectedPaymentId();
    selectedVehicleId.value = _selectedVehicleId();
    syncVisibleTimeSlotSelection();
    if (activeBookingId.value.isEmpty && bookings.isNotEmpty) {
      activeBookingId.value = latestBookingId.value.isNotEmpty
          ? latestBookingId.value
          : bookings.first.id;
    }
  }

  void _applyRouteArguments() {
    final Object? arguments = Get.arguments;
    if (arguments is! Map<String, String>) {
      return;
    }
    final String bookingId = arguments['booking_id']?.trim() ?? '';
    if (bookingId.isNotEmpty) {
      latestBookingId.value = bookingId;
      activeBookingId.value = bookingId;
      selectedBookingTab.value = AppStrings.upcoming;
    }
    final String packageId =
        arguments['service_id']?.replaceFirst('service-', '') ?? '';
    if (packages.any((PackageModel item) => item.id == packageId)) {
      selectPackage(packageId);
    }
    final String locationId = arguments['location_id']?.trim() ?? '';
    final double? latitude = double.tryParse(arguments['latitude'] ?? '');
    final double? longitude = double.tryParse(arguments['longitude'] ?? '');
    if (locationId.isEmpty || latitude == null || longitude == null) {
      return;
    }
    upsertLocation(
      LocationModel(
        id: locationId,
        title: arguments['location_title']?.trim() ?? AppStrings.comeToMe,
        subtitle: arguments['location_subtitle']?.trim() ?? '',
        isSelected: true,
        kind: arguments['location_kind']?.trim() ?? 'garage',
        latitude: latitude,
        longitude: longitude,
      ),
      select: true,
    );
  }

  String _selectedLocationId() {
    return locations.firstWhereOrNull((LocationModel item) {
          return item.isSelected;
        })?.id ??
        '';
  }

  String _selectedTimeSlotId() {
    return timeSlots.firstWhereOrNull((TimeSlotModel item) {
          return item.isSelected;
        })?.id ??
        (timeSlots.isNotEmpty ? timeSlots.first.id : '');
  }

  String _selectedPaymentId() {
    return paymentMethods.firstWhereOrNull((PaymentMethodModel item) {
          return item.isSelected;
        })?.id ??
        (paymentMethods.isNotEmpty ? paymentMethods.first.id : '');
  }

  String _selectedVehicleId() {
    final String currentSelection = selectedVehicleId.value;
    final VehicleModel? selected = vehicles.firstWhereOrNull((
      VehicleModel item,
    ) {
      return item.id == currentSelection;
    });
    if (selected != null) {
      return selected.id;
    }
    final VehicleModel? primaryVehicle = vehicles.firstWhereOrNull((
      VehicleModel item,
    ) {
      return item.isPrimary;
    });
    if (primaryVehicle != null) {
      return primaryVehicle.id;
    }
    return vehicles.isNotEmpty ? vehicles.first.id : '';
  }
}
