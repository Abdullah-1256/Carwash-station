import 'package:carwash/app/core/services/payment_slip_export_service.dart';
import 'package:carwash/app/data/providers/auth_provider.dart';
import 'package:carwash/app/data/providers/booking_provider.dart';
import 'package:carwash/app/data/providers/profile_provider.dart';
import 'package:carwash/app/data/repositories/auth_repository.dart';
import 'package:carwash/app/data/repositories/booking_repository.dart';
import 'package:carwash/app/data/repositories/profile_repository.dart';
import 'package:carwash/app/modules/profile/controllers/profile_controller.dart';
import 'package:get/get.dart';

class ProfileBinding extends Bindings {
  @override
  /// Registers the profile data layer and controller.
  void dependencies() {
    if (!Get.isRegistered<AuthProvider>()) {
      Get.lazyPut<AuthProvider>(() => AuthProvider(), fenix: true);
    }
    if (!Get.isRegistered<IAuthRepository>()) {
      Get.lazyPut<IAuthRepository>(
        () => AuthRepository(Get.find<AuthProvider>()),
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
    if (!Get.isRegistered<BookingProvider>()) {
      Get.lazyPut<BookingProvider>(() => BookingProvider(), fenix: true);
    }
    if (!Get.isRegistered<IBookingRepository>()) {
      Get.lazyPut<IBookingRepository>(
        () => BookingRepository(Get.find<BookingProvider>()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<PaymentSlipExportService>()) {
      Get.lazyPut<PaymentSlipExportService>(
        () => PaymentSlipExportService(),
        fenix: true,
      );
    }
    Get.lazyPut<ProfileController>(
      () => ProfileController(
        Get.find<IProfileRepository>(),
        Get.find<IAuthRepository>(),
        Get.find<IBookingRepository>(),
      ),
      fenix: true,
    );
  }
}
