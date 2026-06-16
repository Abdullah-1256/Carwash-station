import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

abstract class AppDialog {
  /// Opens a confirmation dialog with primary and secondary actions.
  static Future<void> confirm({
    required String title,
    required String message,
    required VoidCallback onConfirm,
  }) {
    return Get.dialog<void>(
      AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          AppButton(
            label: AppStrings.cancel,
            variant: ButtonVariant.ghost,
            isExpanded: false,
            onTap: Get.back<void>,
          ),
          AppButton(
            label: AppStrings.continueText,
            isExpanded: false,
            onTap: () {
              Get.back<void>();
              onConfirm();
            },
          ),
        ],
      ),
    );
  }
}
