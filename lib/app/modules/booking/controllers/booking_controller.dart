import 'dart:async';

import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/utils/booking_time_slot_utils.dart';
import 'package:carwash/app/core/utils/booking_schedule_parser.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/booking_model.dart';
import 'package:carwash/app/data/models/location_model.dart';
import 'package:carwash/app/data/models/package_model.dart';
import 'package:carwash/app/data/models/payment_method_model.dart';
import 'package:carwash/app/data/models/time_slot_model.dart';
import 'package:carwash/app/data/models/vehicle_model.dart';
import 'package:carwash/app/data/repositories/booking_repository.dart';
import 'package:carwash/app/data/repositories/profile_repository.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

part 'booking_controller_selection.dart';
part 'booking_controller_data.dart';
part 'booking_controller_flow.dart';

class BookingController extends GetxController {
  BookingController(this._bookingRepository, this._profileRepository);

  final IBookingRepository _bookingRepository;
  final IProfileRepository _profileRepository;
  final RxList<PackageModel> packages = <PackageModel>[].obs;
  final RxList<LocationModel> locations = <LocationModel>[].obs;
  final RxList<TimeSlotModel> timeSlots = <TimeSlotModel>[].obs;
  final RxList<PaymentMethodModel> paymentMethods = <PaymentMethodModel>[].obs;
  final RxList<VehicleModel> vehicles = <VehicleModel>[].obs;
  final RxList<BookingModel> bookings = <BookingModel>[].obs;
  final RxList<String> selectedExtras = <String>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString selectedPackageId = ''.obs;
  final RxString selectedLocationId = ''.obs;
  final RxString selectedTimeSlotId = ''.obs;
  final RxString selectedPaymentId = ''.obs;
  final RxString selectedVehicleId = ''.obs;
  final RxString selectedBookingTab = AppStrings.upcoming.obs;
  final RxString latestBookingId = ''.obs;
  final RxString activeBookingId = ''.obs;
  final RxInt rating = 5.obs;
  final Rx<DateTime> selectedDate = DateUtils.dateOnly(DateTime.now()).obs;
  final Rx<DateTime> scheduleReferenceTime = DateTime.now().obs;
  final TextEditingController reviewController = TextEditingController();
  Timer? _scheduleRefreshTimer;
  bool _hasLoadedFlowData = false;
  bool _hasLoadedBookingHistory = false;

  PackageModel? get selectedPackage =>
      packages.firstWhereOrNull((PackageModel item) {
        return item.id == selectedPackageId.value;
      });

  VehicleModel? get selectedVehicle =>
      vehicles.firstWhereOrNull((VehicleModel item) {
        return item.id == selectedVehicleId.value;
      });

  BookingModel? get activeBooking =>
      bookings.firstWhereOrNull((BookingModel item) {
        return item.id == activeBookingId.value;
      });

  List<BookingModel> get filteredBookings =>
      bookings.where((BookingModel item) {
        return item.status == selectedBookingTab.value;
      }).toList();

  @override
  /// Loads the booking flow data on controller initialization.
  void onInit() {
    super.onInit();
    _startScheduleRefreshTimer();
    loadInitialDataForRoute();
  }

  /// Selects a booking package.
  void selectPackage(String packageId) {
    selectedPackageId.value = packageId;
    selectedExtras.assignAll(selectedPackage?.features ?? <String>[]);
  }

  /// Toggles an extra service selection.
  void toggleExtra(String extra) {
    if (selectedExtras.contains(extra)) {
      selectedExtras.remove(extra);
      return;
    }
    selectedExtras.add(extra);
  }

  /// Selects a delivery location option.
  void selectLocation(String locationId) {
    selectedLocationId.value = locationId;
    locations.assignAll(_mapLocations(locationId));
  }

  /// Selects an available time slot.
  void selectTimeSlot(String slotId) {
    selectedTimeSlotId.value = slotId;
    timeSlots.assignAll(_mapTimeSlots(slotId));
  }

  /// Selects a payment method.
  void selectPaymentMethod(String paymentId) {
    selectedPaymentId.value = paymentId;
    paymentMethods.assignAll(_mapPaymentMethods(paymentId));
  }

  /// Selects a saved vehicle for the booking flow.
  void selectVehicle(String vehicleId) => selectedVehicleId.value = vehicleId;

  /// Changes the booking tab shown in the bookings screen.
  void selectBookingTab(String tab) => selectedBookingTab.value = tab;

  /// Selects a booking for details, tracking, or review flows.
  void selectBooking(String bookingId) => activeBookingId.value = bookingId;

  /// Updates the review star rating.
  void updateRating(int value) => rating.value = value;

  /// Opens the live tracking screen for the selected booking.
  void openTracking([BookingModel? booking]) {
    final BookingModel? selectedBooking = booking ?? activeBooking;
    if (selectedBooking != null &&
        BookingScheduleParser.isExpired(selectedBooking.schedule)) {
      selectBooking(selectedBooking.id);
      AppSnackbar.info(AppStrings.orderExpired);
      return;
    }
    _openBookingRoute(AppRoutes.tracking, booking);
  }

  /// Opens the review screen for the selected booking.
  void openReview([BookingModel? booking]) {
    _openBookingRoute(AppRoutes.review, booking);
  }

  /// Displays a confirmation and returns to bookings.
  void submitReview() {
    AppSnackbar.success(AppStrings.review);
    openBookings();
  }

  @override
  /// Disposes the booking flow text controllers.
  void onClose() {
    _scheduleRefreshTimer?.cancel();
    reviewController.dispose();
    super.onClose();
  }

  /// Resets in-memory booking state when the user logs out.
  /// Clears lists and resets selection and loading flags.
  void resetState() {
    packages.clear();
    locations.clear();
    timeSlots.clear();
    paymentMethods.clear();
    vehicles.clear();
    bookings.clear();
    selectedExtras.clear();
    isLoading.value = false;
    errorMessage.value = '';
    selectedPackageId.value = '';
    selectedLocationId.value = '';
    selectedTimeSlotId.value = '';
    selectedPaymentId.value = '';
    selectedVehicleId.value = '';
    selectedBookingTab.value = AppStrings.upcoming;
    latestBookingId.value = '';
    activeBookingId.value = '';
    rating.value = 5;
    _hasLoadedFlowData = false;
    _hasLoadedBookingHistory = false;
  }

  void _startScheduleRefreshTimer() {
    _scheduleRefreshTimer?.cancel();
    _scheduleRefreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      refreshScheduleAvailability();
    });
  }
}
