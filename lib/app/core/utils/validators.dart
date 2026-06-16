import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:get/get.dart';

abstract class Validators {
  /// Validates text fields that must not be empty.
  static String? requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.requiredField;
    }
    return null;
  }

  /// Validates e-mail address input fields.
  static String? email(String? value) {
    final String? emptyError = requiredField(value);
    if (emptyError != null) {
      return emptyError;
    }
    if (!GetUtils.isEmail(value!.trim())) {
      return AppStrings.invalidEmail;
    }
    return null;
  }

  /// Validates password fields.
  static String? password(String? value) {
    final String? emptyError = requiredField(value);
    if (emptyError != null) {
      return emptyError;
    }
    if (value!.trim().length < 6) {
      return AppStrings.invalidPassword;
    }
    return null;
  }
}
