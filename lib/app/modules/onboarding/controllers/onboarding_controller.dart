import 'package:carwash/app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingController extends GetxController {
  final PageController pageController = PageController();
  final RxInt currentPage = 0.obs;

  /// Updates the current onboarding page index.
  void onPageChanged(int index) {
    currentPage.value = index;
  }

  /// Advances the page view or routes to login on the last slide.
  Future<void> next() async {
    if (currentPage.value >= 2) {
      Get.offNamed(AppRoutes.login);
      return;
    }
    await pageController.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  /// Skips the onboarding flow and goes to login.
  void skip() {
    Get.offNamed(AppRoutes.login);
  }

  @override
  /// Disposes the onboarding page controller.
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
