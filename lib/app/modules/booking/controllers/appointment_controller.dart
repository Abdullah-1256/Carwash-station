import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/services/auth_service.dart';
import 'package:carwash/app/core/services/location_service.dart';
import 'package:carwash/app/core/services/stripe_service.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/booking_model.dart';
import 'package:carwash/app/data/models/live_location_model.dart';
import 'package:carwash/app/data/models/location_model.dart';
import 'package:carwash/app/data/models/package_model.dart';
import 'package:carwash/app/data/models/payment_intent_model.dart';
import 'package:carwash/app/data/models/payment_method_model.dart';
import 'package:carwash/app/data/models/time_slot_model.dart';
import 'package:carwash/app/data/models/vehicle_model.dart';
import 'package:carwash/app/data/repositories/booking_repository.dart';
import 'package:carwash/app/data/repositories/payment_repository.dart';
import 'package:carwash/app/modules/booking/controllers/booking_controller.dart';
import 'package:carwash/app/modules/home/controllers/home_controller.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';

part 'appointment_controller_helpers.dart';

class AppointmentController extends GetxController {
  AppointmentController(this._bookingRepository, this._paymentRepository);

  final IBookingRepository _bookingRepository;
  final IPaymentRepository _paymentRepository;
  final BookingController bookingController = Get.find<BookingController>();
  final AuthService _authService = Get.find<AuthService>();
  final LocationService _locationService = Get.find<LocationService>();
  final StripeService _stripeService = Get.find<StripeService>();
  final RxBool isSubmitting = false.obs;
  final TextEditingController notesController = TextEditingController();

  /// Creates the appointment booking and opens the confirmation screen.
  Future<void> submitAppointment() async {
    if (bookingController.selectedPackage == null) {
      AppSnackbar.error(AppStrings.selectPackageError);
      return;
    }
    if (_selectedLocation == null) {
      AppSnackbar.error(AppStrings.selectLocationError);
      return;
    }
    if (_selectedTimeSlot == null) {
      AppSnackbar.error(AppStrings.selectTimeSlotError);
      return;
    }
    if (_selectedVehicle == null) {
      AppSnackbar.error(AppStrings.selectVehicleError);
      return;
    }
    if (_selectedPaymentMethod == null) {
      AppSnackbar.error(AppStrings.selectPaymentMethodError);
      return;
    }
    if (!_authService.isAuthenticated) {
      AppSnackbar.info(AppStrings.signInToContinueBooking);
      Get.toNamed(AppRoutes.login);
      return;
    }
    try {
      isSubmitting.value = true;
      final BookingModel booking = _buildBooking();
      await _persistSelectedLocation();
      final BookingModel createdBooking = await _bookingRepository
          .createBooking(booking);
      final BookingModel savedBooking = await _bookingWithStripePayment(
        createdBooking,
      );
      bookingController.latestBookingId.value = savedBooking.id;
      bookingController.selectBooking(savedBooking.id);
      bookingController.upsertBooking(savedBooking);
      await _refreshHomeState();
      AppSnackbar.success(AppStrings.appointmentBooked);
      Get.offNamed(AppRoutes.confirmed);
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to create appointment.',
        error: error,
        stackTrace: stackTrace,
      );
      AppSnackbar.error(_errorMessage(error));
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<BookingModel> _bookingWithStripePayment(BookingModel booking) async {
    if (_selectedPaymentMethod?.id != AppStrings.stripePaymentMethodId) {
      return booking;
    }
    if (booking.id.trim().isEmpty) {
      throw StateError(AppStrings.genericError);
    }

    bool shouldDeleteBooking = true;
    try {
      final PaymentIntentModel intent = await _paymentRepository
          .createPaymentIntent(
            amount: _stripeMinorAmount(booking.amount),
            currency: _stripeCurrency,
            bookingReference: booking.id,
            packageId: booking.packageId,
          );
      final BookingModel savedBooking = await _bookingRepository
          .updateBookingStripeIntentId(
            bookingId: booking.id,
            stripePaymentIntentId: intent.paymentIntentId,
          );
      await _stripeService.presentPaymentSheet(
        clientSecret: intent.clientSecret,
      );
      shouldDeleteBooking = false;
      return _markStripeBookingPaid(savedBooking);
    } catch (error, stackTrace) {
      if (shouldDeleteBooking) {
        await _discardUnpaidBooking(booking.id, error, stackTrace);
      }
      rethrow;
    }
  }

  BookingModel _buildBooking() {
    final PackageModel? package = bookingController.selectedPackage;
    final LocationModel? location = _selectedLocation;
    final LiveLocationModel? liveLocation =
        _locationService.currentLocation.value;
    final vehicle = _selectedVehicle;
    return BookingModel(
      id: '',
      packageId: package?.id ?? '',
      paymentMethodId: bookingController.selectedPaymentId.value,
      paymentStatus: AppStrings.paymentPending,
      status: AppStrings.upcoming,
      schedule: bookingController.selectedScheduleLabel,
      scheduledAt: bookingController.selectedScheduleAt,
      serviceName: package?.name ?? '',
      address: _resolvedAddress(location, liveLocation),
      amount: package?.price ?? 0,
      vehicle: vehicle?.name ?? '',
      vehiclePlate: vehicle?.plate ?? '',
      notes: notesController.text.trim(),
      latitude: _resolvedLatitude(location, liveLocation),
      longitude: _resolvedLongitude(location, liveLocation),
      badges: const <String>['Track', 'Scheduled'],
    );
  }

  int _stripeMinorAmount(double amount) {
    return (amount * 100).round();
  }

  Future<BookingModel> _markStripeBookingPaid(BookingModel booking) async {
    try {
      return await _bookingRepository.updateBookingPaymentStatus(
        bookingId: booking.id,
        paymentStatus: AppStrings.paymentPaid,
      );
    } catch (error, stackTrace) {
      Helpers.logger.w(
        'Stripe payment succeeded, but the booking status update failed.',
        error: error,
        stackTrace: stackTrace,
      );
      return booking.copyWith(paymentStatus: AppStrings.paymentPaid);
    }
  }

  String get _stripeCurrency {
    final String currency =
        dotenv.env[AppStrings.stripeCurrencyEnv]?.trim().toLowerCase() ?? '';
    return currency.isEmpty ? AppStrings.stripeDefaultCurrency : currency;
  }

  VehicleModel? get _selectedVehicle => bookingController.selectedVehicle;

  @override
  /// Disposes the appointment form controllers.
  void onClose() {
    notesController.dispose();
    super.onClose();
  }
}
