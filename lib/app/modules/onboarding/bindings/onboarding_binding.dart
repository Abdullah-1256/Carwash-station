import 'package:carwash/app/modules/onboarding/controllers/onboarding_controller.dart';
import 'package:get/get.dart';

class OnboardingBinding extends Bindings {
  @override
  /// Registers the onboarding controller.
  void dependencies() {
    Get.lazyPut<OnboardingController>(() => OnboardingController());
  }
}
