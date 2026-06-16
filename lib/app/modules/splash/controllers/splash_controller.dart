import 'dart:async';

import 'package:carwash/app/core/services/auth_service.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  Timer? _navigationTimer;

  @override
  /// Starts the splash timer when the controller is ready.
  void onReady() {
    super.onReady();
    _navigationTimer = Timer(const Duration(seconds: 2), () {
      if (Get.currentRoute == AppRoutes.splash) {
        final AuthService authService = Get.find<AuthService>();
        if (authService.isAuthenticated) {
          Get.offNamed(authService.authenticatedRoute);
        } else {
          Get.offNamed(AppRoutes.onboarding);
        }
      }
    });
  }

  @override
  /// Cancels pending splash navigation work.
  void onClose() {
    _navigationTimer?.cancel();
    super.onClose();
  }
}
