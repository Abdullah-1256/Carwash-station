import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

abstract class AppSnackbar {
  /// Shows a success snackbar message.
  static void success(String message) {
    _show(message: message, backgroundColor: AppColors.success);
  }

  /// Shows an error snackbar message.
  static void error(String message) {
    _show(message: message, backgroundColor: AppColors.danger);
  }

  /// Shows an info snackbar message.
  static void info(String message) {
    _show(message: message, backgroundColor: AppColors.info);
  }

  static void _show({required String message, required Color backgroundColor}) {
    Get.closeAllSnackbars();
    Get.snackbar(
      '',
      message,
      margin: const EdgeInsets.all(16),
      borderRadius: 16,
      backgroundColor: backgroundColor,
      colorText: AppColors.surface,
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
