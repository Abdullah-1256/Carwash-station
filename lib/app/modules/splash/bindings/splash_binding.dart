import 'package:carwash/app/modules/splash/controllers/splash_controller.dart';
import 'package:get/get.dart';

class SplashBinding extends Bindings {
  @override
  /// Registers the splash screen controller.
  void dependencies() {
    Get.put<SplashController>(SplashController());
  }
}
