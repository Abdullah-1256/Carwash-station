import 'package:carwash/app/core/services/location_service.dart';
import 'package:carwash/app/data/providers/booking_provider.dart';
import 'package:carwash/app/data/providers/payment_provider.dart';
import 'package:carwash/app/data/providers/profile_provider.dart';
import 'package:carwash/app/data/repositories/booking_repository.dart';
import 'package:carwash/app/data/repositories/payment_repository.dart';
import 'package:carwash/app/data/repositories/profile_repository.dart';
import 'package:carwash/app/modules/booking/controllers/appointment_controller.dart';
import 'package:carwash/app/modules/booking/controllers/booking_controller.dart';
import 'package:carwash/app/modules/booking/controllers/booking_location_controller.dart';
import 'package:carwash/app/modules/booking/controllers/tracking_controller.dart';
import 'package:get/get.dart';

class BookingBinding extends Bindings {
  @override
  /// Registers the booking flow data layer and controller.
  void dependencies() {
    if (!Get.isRegistered<BookingProvider>()) {
      Get.lazyPut<BookingProvider>(() => BookingProvider(), fenix: true);
    }
    if (!Get.isRegistered<IBookingRepository>()) {
      Get.lazyPut<IBookingRepository>(
        () => BookingRepository(Get.find<BookingProvider>()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<PaymentProvider>()) {
      Get.lazyPut<PaymentProvider>(() => PaymentProvider(), fenix: true);
    }
    if (!Get.isRegistered<IPaymentRepository>()) {
      Get.lazyPut<IPaymentRepository>(
        () => PaymentRepository(Get.find<PaymentProvider>()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<ProfileProvider>()) {
      Get.lazyPut<ProfileProvider>(() => ProfileProvider(), fenix: true);
    }
    if (!Get.isRegistered<IProfileRepository>()) {
      Get.lazyPut<IProfileRepository>(
        () => ProfileRepository(Get.find<ProfileProvider>()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<BookingController>()) {
      Get.lazyPut<BookingController>(
        () => BookingController(
          Get.find<IBookingRepository>(),
          Get.find<IProfileRepository>(),
        ),
        fenix: true,
      );
    }
    if (!Get.isRegistered<AppointmentController>()) {
      Get.lazyPut<AppointmentController>(
        () => AppointmentController(
          Get.find<IBookingRepository>(),
          Get.find<IPaymentRepository>(),
        ),
        fenix: true,
      );
    }
    if (!Get.isRegistered<BookingLocationController>()) {
      Get.lazyPut<BookingLocationController>(
        () => BookingLocationController(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<TrackingController>()) {
      Get.lazyPut<TrackingController>(
        () => TrackingController(
          Get.find<BookingController>(),
          Get.find<LocationService>(),
        ),
        fenix: true,
      );
    }
  }
}
