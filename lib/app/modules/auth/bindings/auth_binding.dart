import 'package:carwash/app/data/providers/auth_provider.dart';
import 'package:carwash/app/data/repositories/auth_repository.dart';
import 'package:carwash/app/modules/auth/controllers/auth_controller.dart';
import 'package:get/get.dart';

class AuthBinding extends Bindings {
  AuthBinding({required this.tag});

  final String tag;

  @override
  /// Registers the auth data layer and the tagged auth controller.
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
    if (!Get.isRegistered<AuthController>(tag: tag)) {
      Get.lazyPut<AuthController>(
        () => AuthController(Get.find<IAuthRepository>()),
        tag: tag,
        fenix: true,
      );
    }
  }
}
