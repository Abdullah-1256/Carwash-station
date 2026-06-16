import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/services/auth_service.dart';
import 'package:carwash/app/core/services/notification_service.dart';
import 'package:carwash/app/core/services/storage_service.dart';
import 'package:carwash/app/data/models/user_model.dart';
import 'package:carwash/app/data/providers/auth_provider.dart';
import 'package:get/get.dart';
import 'package:carwash/app/modules/booking/controllers/booking_controller.dart';

abstract class IAuthRepository {
  /// Signs in a user and returns the active user model.
  Future<UserModel> login({required String email, required String password});

  /// Registers a new user and returns the active user model.
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  });

  /// Sends OTP to the user's phone.
  Future<void> sendOtp({required String phone});

  /// Sends OTP to the user's email.
  Future<void> sendOtpEmail({required String email});

  /// Verifies OTP and signs in the user.
  Future<UserModel> verifyOtp({required String phone, required String otp});

  /// Verifies OTP sent to the user's email and signs in.
  Future<UserModel> verifyOtpEmail({
    required String email,
    required String otp,
  });

  /// Returns the current user if one exists.
  Future<UserModel?> currentUser();

  /// Signs the active user out.
  Future<void> logout();
}

class AuthRepository implements IAuthRepository {
  final AuthProvider _authProvider;
  final AuthService _authService = Get.find<AuthService>();
  final StorageService _storageService = Get.find<StorageService>();

  AuthRepository(this._authProvider);

  @override
  /// Signs in a user and stores the active session in memory.
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final UserModel user = await _authProvider.login(
      email: email,
      password: password,
    );
    await _authService.syncSession();
    if (!_authService.isAuthenticated) {
      throw StateError(AppStrings.loginError);
    }
    await _storageService.write('user_email', user.email);
    return user;
  }

  @override
  /// Registers a new user and stores the active session in memory.
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final UserModel user = await _authProvider.register(
      name: name,
      email: email,
      password: password,
    );
    await _authService.syncSession();
    if (!_authService.isAuthenticated) {
      throw StateError(AppStrings.verifyEmailToContinue);
    }
    await _storageService.write('user_email', user.email);
    return user;
  }

  @override
  /// Returns the current user if one exists.
  Future<UserModel?> currentUser() {
    return _authProvider.currentUser();
  }

  @override
  /// Sends OTP to the user's phone.
  Future<void> sendOtp({required String phone}) async {
    await _authProvider.sendOtp(phone: phone);
  }

  @override
  /// Sends OTP to the user's email.
  Future<void> sendOtpEmail({required String email}) async {
    await _authProvider.sendOtpEmail(email: email);
  }

  @override
  /// Verifies OTP and signs in the user.
  Future<UserModel> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    final UserModel user = await _authProvider.verifyOtp(
      phone: phone,
      otp: otp,
    );
    await _authService.syncSession();
    if (!_authService.isAuthenticated) {
      throw StateError('OTP verification failed');
    }
    await _storageService.write('user_phone', user.phone);
    return user;
  }

  @override
  Future<UserModel> verifyOtpEmail({
    required String email,
    required String otp,
  }) async {
    final UserModel user = await _authProvider.verifyOtpEmail(
      email: email,
      otp: otp,
    );
    await _authService.syncSession();
    if (!_authService.isAuthenticated) {
      throw StateError('OTP verification failed');
    }
    await _storageService.write('user_email', user.email);
    return user;
  }

  @override
  /// Signs the active user out and clears the session state.
  Future<void> logout() async {
    if (Get.isRegistered<NotificationService>()) {
      await Get.find<NotificationService>().detachTokenFromUser();
    }
    // Clear booking controller state before signing out to avoid data leaks
    if (Get.isRegistered<BookingController>()) {
      try {
        Get.find<BookingController>().resetState();
      } catch (_) {
        // ignore errors during cleanup
      }
    }
    await _authProvider.logout();
    await _authService.clear();
  }
}
