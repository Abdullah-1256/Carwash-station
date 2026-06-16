import 'package:carwash/app/data/providers/auth_provider.dart';
import 'package:carwash/app/data/repositories/auth_repository.dart';
import 'package:carwash/app/modules/auth/controllers/otp_controller.dart';
import 'package:get/get.dart';

class OtpBinding extends Bindings {
  OtpBinding({required this.tag});

  final String tag;

  @override
  /// Registers the OTP data layer and the tagged OTP controller.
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
    if (!Get.isRegistered<OtpController>(tag: tag)) {
      Get.lazyPut<OtpController>(
        () => OtpController(Get.find<IAuthRepository>()),
        tag: tag,
        fenix: true,
      );
    }
  }
}
