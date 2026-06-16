part of 'booking_controller.dart';

extension BookingControllerFlow on BookingController {
  List<DateTime> get scheduleDates => List<DateTime>.generate(7, (int index) {
    return DateUtils.dateOnly(
      scheduleReferenceTime.value.add(Duration(days: index)),
    );
  });

  List<TimeSlotModel> get visibleTimeSlots {
    return timeSlots.where((TimeSlotModel slot) {
      return !_isPastTimeSlot(slot);
    }).toList();
  }

  String get selectedScheduleLabel {
    final TimeSlotModel? slot = timeSlots.firstWhereOrNull((
      TimeSlotModel item,
    ) {
      return item.id == selectedTimeSlotId.value;
    });
    if (slot == null) {
      return '';
    }
    final String dateLabel = DateFormat(
      'EEE, MMM d',
    ).format(selectedDate.value);
    return '$dateLabel • ${slot.label}';
  }

  /// Returns the selected appointment time as a local date-time.
  DateTime? get selectedScheduleAt {
    final TimeSlotModel? slot = timeSlots.firstWhereOrNull((
      TimeSlotModel item,
    ) {
      return item.id == selectedTimeSlotId.value;
    });
    if (slot == null) {
      return null;
    }
    return BookingTimeSlotUtils.toDateTime(
      date: DateUtils.dateOnly(selectedDate.value),
      slot: slot,
    );
  }

  /// Selects the appointment date.
  void selectDate(DateTime date) {
    selectedDate.value = DateUtils.dateOnly(date);
    syncVisibleTimeSlotSelection();
  }

  /// Refreshes the visible schedule list against the current local time.
  void refreshScheduleAvailability() {
    final DateTime currentTime = DateTime.now();
    scheduleReferenceTime.value = currentTime;
    final DateTime today = DateUtils.dateOnly(currentTime);
    if (selectedDate.value.isBefore(today)) {
      selectedDate.value = today;
    }
    syncVisibleTimeSlotSelection();
  }

  /// Ensures the selected time slot is still valid for the chosen date.
  void syncVisibleTimeSlotSelection() {
    final TimeSlotModel? selectedSlot = visibleTimeSlots.firstWhereOrNull((
      TimeSlotModel item,
    ) {
      return item.id == selectedTimeSlotId.value;
    });
    if (selectedSlot?.isAvailable ?? false) {
      timeSlots.assignAll(_mapTimeSlots(selectedSlot!.id));
      return;
    }
    final TimeSlotModel? nextSlot = visibleTimeSlots.firstWhereOrNull((
      TimeSlotModel item,
    ) {
      return item.isAvailable;
    });
    final String nextId = nextSlot?.id ?? '';
    selectedTimeSlotId.value = nextId;
    timeSlots.assignAll(_mapTimeSlots(nextId));
  }

  /// Inserts or updates a location option in the active list.
  void upsertLocation(LocationModel location, {bool select = false}) {
    final int index = locations.indexWhere(
      (LocationModel item) => item.id == location.id,
    );
    if (index == -1) {
      locations.add(location);
    } else {
      locations[index] = location;
    }
    if (select) {
      selectLocation(location.id);
    }
  }

  /// Inserts or updates a saved booking locally after a successful write.
  void upsertBooking(BookingModel booking) {
    final int index = bookings.indexWhere(
      (BookingModel item) => item.id == booking.id,
    );
    if (index == -1) {
      bookings.insert(0, booking);
      return;
    }
    bookings[index] = booking;
  }

  /// Navigates to the location step.
  void continueFromPackage() {
    if (selectedPackage == null) {
      AppSnackbar.error(AppStrings.selectPackageError);
      return;
    }
    Get.toNamed(AppRoutes.pickLocation);
  }

  /// Navigates to the schedule step.
  void continueFromLocation() {
    if (selectedLocationId.value.isEmpty) {
      AppSnackbar.error(AppStrings.selectLocationError);
      return;
    }
    Get.toNamed(AppRoutes.schedule);
  }

  /// Navigates to the payment step.
  void continueFromSchedule() {
    if (selectedTimeSlotId.value.isEmpty) {
      AppSnackbar.error(AppStrings.selectTimeSlotError);
      return;
    }
    if (selectedVehicle == null) {
      AppSnackbar.error(AppStrings.selectVehicleError);
      return;
    }
    Get.toNamed(AppRoutes.payment);
  }

  /// Opens the vehicle management screen and refreshes saved vehicles.
  Future<void> openVehicles() async {
    await Get.toNamed(AppRoutes.vehicles);
    await loadSavedVehicles(forceRefresh: true);
  }

  bool _isPastTimeSlot(TimeSlotModel slot) {
    return BookingTimeSlotUtils.isPast(
      selectedDate: selectedDate.value,
      slot: slot,
      referenceTime: scheduleReferenceTime.value,
    );
  }
}
