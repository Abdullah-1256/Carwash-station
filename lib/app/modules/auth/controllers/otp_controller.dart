import 'dart:async';

import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/services/auth_service.dart';
import 'package:carwash/app/core/utils/validators.dart';
import 'package:carwash/app/data/repositories/auth_repository.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OtpController extends GetxController {
  OtpController(this._authRepository);

  final IAuthRepository _authRepository;
  final AuthService _authService = Get.find<AuthService>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final FocusNode emailFocusNode = FocusNode();

  final List<TextEditingController> otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> otpFocusNodes = List.generate(6, (_) => FocusNode());

  final RxBool isLoading = false.obs;
  final RxBool canResendOtp = false.obs;
  final RxInt resendCountdown = 60.obs;

  String get email => emailController.text.trim();
  String get verificationEmail {
    final Object? routeArgument = Get.arguments;
    if (routeArgument is String && routeArgument.trim().isNotEmpty) {
      return routeArgument.trim();
    }
    return email;
  }

  String get otp => otpControllers.map((c) => c.text).join();

  Timer? _resendTimer;

  /// Returns the email validation callback for the OTP form.
  String? emailValidator(String? value) => Validators.email(value);

  @override
  /// Releases the OTP text input resources.
  void onClose() {
    emailController.dispose();
    emailFocusNode.dispose();
    for (final c in otpControllers) {
      c.dispose();
    }
    for (final n in otpFocusNodes) {
      n.dispose();
    }
    _resendTimer?.cancel();
    super.onClose();
  }

  /// Routes back to the login screen with a fresh auth stack.
  void backToLogin() {
    Get.offAllNamed(AppRoutes.login);
  }

  /// Sends an email OTP to the current address.
  Future<void> sendOtp() async {
    final FormState? state = formKey.currentState;
    if (state == null || !state.validate()) {
      return;
    }
    try {
      isLoading.value = true;
      _clearOtpFields();
      await _authRepository.sendOtpEmail(email: email);
      Get.toNamed(AppRoutes.otpVerify, arguments: email);
      startResendCountdown();
    } catch (error) {
      AppSnackbar.error(AppStrings.genericError);
    } finally {
      isLoading.value = false;
    }
  }

  /// Verifies the entered email OTP and signs the user in.
  Future<void> verifyOtp() async {
    final String currentEmail = verificationEmail;
    if (currentEmail.isEmpty) {
      AppSnackbar.error(AppStrings.genericError);
      return;
    }
    if (otp.length != 6) {
      AppSnackbar.error('Please enter the complete 6-digit code');
      return;
    }
    try {
      isLoading.value = true;
      await _authRepository.verifyOtpEmail(email: currentEmail, otp: otp);
      Get.offAllNamed(_authService.authenticatedRoute);
    } catch (error) {
      AppSnackbar.error(AppStrings.genericError);
    } finally {
      isLoading.value = false;
    }
  }

  /// Resends the email OTP when the cooldown has completed.
  Future<void> resendOtp() async {
    if (!canResendOtp.value) return;
    final String currentEmail = verificationEmail;
    if (currentEmail.isEmpty) {
      AppSnackbar.error(AppStrings.genericError);
      return;
    }
    try {
      canResendOtp.value = false;
      resendCountdown.value = 60;
      startResendCountdown();
      await _authRepository.sendOtpEmail(email: currentEmail);
      AppSnackbar.success('OTP sent successfully');
    } catch (error) {
      AppSnackbar.error(AppStrings.genericError);
      canResendOtp.value = true;
    }
  }

  /// Starts the resend countdown for the OTP flow.
  void startResendCountdown() {
    canResendOtp.value = false;
    resendCountdown.value = 60;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendCountdown.value <= 0) {
        timer.cancel();
        canResendOtp.value = true;
        return;
      }
      resendCountdown.value -= 1;
    });
  }

  void _clearOtpFields() {
    for (final TextEditingController controller in otpControllers) {
      controller.clear();
    }
  }
}
