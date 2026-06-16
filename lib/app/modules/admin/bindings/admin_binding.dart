import 'package:carwash/app/data/providers/admin_provider.dart';
import 'package:carwash/app/data/providers/auth_provider.dart';
import 'package:carwash/app/data/repositories/admin_repository.dart';
import 'package:carwash/app/data/repositories/auth_repository.dart';
import 'package:carwash/app/modules/admin/controllers/admin_controller.dart';
import 'package:get/get.dart';

class AdminBinding extends Bindings {
  @override
  /// Registers the admin data layer and controller.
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
    if (!Get.isRegistered<AdminProvider>()) {
      Get.lazyPut<AdminProvider>(() => AdminProvider(), fenix: true);
    }
    if (!Get.isRegistered<IAdminRepository>()) {
      Get.lazyPut<IAdminRepository>(
        () => AdminRepository(Get.find<AdminProvider>()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<AdminController>()) {
      Get.put<AdminController>(
        AdminController(
          Get.find<IAdminRepository>(),
          Get.find<IAuthRepository>(),
        ),
        permanent: true,
      );
    }
  }
}
