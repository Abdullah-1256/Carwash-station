import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/services/auth_service.dart';
import 'package:carwash/app/core/utils/validators.dart';
import 'package:carwash/app/data/repositories/auth_repository.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  AuthController(this._authRepository);

  final IAuthRepository _authRepository;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final FocusNode nameFocusNode = FocusNode();
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();
  final FocusNode confirmPasswordFocusNode = FocusNode();
  final List<TextEditingController> otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> otpFocusNodes = List.generate(6, (_) => FocusNode());
  final AuthService _authService = Get.find<AuthService>();
  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool otpComplete = false.obs;
  final RxBool canResendOtp = false.obs;
  final RxInt resendCountdown = 30.obs;

  /// Returns the name validation callback.
  String? nameValidator(String? value) => Validators.requiredField(value);

  /// Returns the email validation callback.
  String? emailValidator(String? value) => Validators.email(value);

  /// Returns the password validation callback.
  String? passwordValidator(String? value) => Validators.password(value);

  /// Returns the confirm password validation callback.
  String? confirmPasswordValidator(String? value) {
    if (value != passwordController.text) {
      return 'Passwords do not match';
    }
    return Validators.password(value);
  }

  /// Returns the phone validation callback.
  String? phoneValidator(String? value) => Validators.requiredField(value);

  /// Toggles password obscuring for the login field.
  void togglePassword() {
    obscurePassword.value = !obscurePassword.value;
  }

  /// Checks if all OTP fields are filled.
  void checkOtpComplete() {
    otpComplete.value = otpControllers.every((controller) => controller.text.isNotEmpty);
  }

  /// Starts the resend countdown timer.
  void startResendCountdown() {
    canResendOtp.value = false;
    resendCountdown.value = 30;
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      resendCountdown.value--;
      if (resendCountdown.value <= 0) {
        canResendOtp.value = true;
        return false;
      }
      return true;
    });
  }

  /// Sends OTP to the user's phone and navigates to verification screen.
  Future<void> sendOtp() async {
    final FormState? state = formKey.currentState;
    if (state == null || !state.validate()) {
      return;
    }

    try {
      isLoading.value = true;
      await _authRepository.sendOtp(phone: phoneController.text.trim());
      Get.toNamed(AppRoutes.otpVerification);
      startResendCountdown();
    } catch (error) {
      if (error is AuthException) {
        AppSnackbar.error(error.message);
      } else if (error is StateError) {
        AppSnackbar.error(error.message.toString());
      } else {
        AppSnackbar.error('Failed to send OTP');
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Verifies the OTP and signs the user in.
  Future<void> verifyOtp() async {
    final String otp = otpControllers.map((controller) => controller.text).join();
    if (otp.length != 6) {
      AppSnackbar.error('Please enter complete OTP');
      return;
    }

    try {
      isLoading.value = true;
      await _authRepository.verifyOtp(phone: phoneController.text.trim(), otp: otp);
      Get.offAllNamed(_authService.authenticatedRoute);
    } catch (error) {
      if (error is AuthException) {
        AppSnackbar.error(error.message);
      } else if (error is StateError) {
        AppSnackbar.error(error.message.toString());
      } else {
        AppSnackbar.error('Invalid OTP');
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Resends the OTP to the user's phone.
  Future<void> resendOtp() async {
    try {
      isLoading.value = true;
      await _authRepository.sendOtp(phone: phoneController.text.trim());
      startResendCountdown();
      AppSnackbar.info('OTP sent successfully');
    } catch (error) {
      AppSnackbar.error('Failed to resend OTP');
    } finally {
      isLoading.value = false;
    }
  }

  /// Signs in an existing user and routes to the correct surface.
  Future<void> login() async {
    final FormState? state = formKey.currentState;
    if (state == null || !state.validate()) {
      return;
    }

    try {
      isLoading.value = true;
      await _authRepository.login(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      Get.offAllNamed(_authService.authenticatedRoute);
    } catch (error) {
      if (error is AuthException) {
        AppSnackbar.error(error.message);
      } else if (error is StateError) {
        AppSnackbar.info(error.message.toString());
      } else {
        AppSnackbar.error(AppStrings.genericError);
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Registers a new user and routes to the correct surface.
  Future<void> register() async {
    final FormState? state = formKey.currentState;
    if (state == null || !state.validate()) {
      return;
    }

    try {
      isLoading.value = true;
      await _authRepository.register(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      Get.offAllNamed(_authService.authenticatedRoute);
    } catch (error) {
      if (error is AuthException) {
        AppSnackbar.error(error.message);
      } else if (error is StateError) {
        AppSnackbar.info(error.message.toString());
      } else {
        AppSnackbar.error(AppStrings.genericError);
      }
    } finally {
      isLoading.value = false;
    }
  }

  @override
  /// Disposes the auth text controllers.
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    nameFocusNode.dispose();
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    confirmPasswordFocusNode.dispose();
    for (final controller in otpControllers) {
      controller.dispose();
    }
    for (final focusNode in otpFocusNodes) {
      focusNode.dispose();
    }
    super.onClose();
  }
}
