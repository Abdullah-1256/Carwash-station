import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/services/supabase_service.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/user_model.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();

  /// Signs in the user with Supabase or returns a local demo user.
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    if (!_supabaseService.isConfigured) {
      throw StateError(AppStrings.genericError);
    }

    final AuthResponse response = await _supabaseService.client!.auth
        .signInWithPassword(email: email, password: password);
    final User? user = response.user;
    if (user == null) {
      throw Exception('User is missing from Supabase response.');
    }
    Helpers.logApiResponse(
      source: 'supabase.auth.signInWithPassword',
      data: <String, String>{'user_id': user.id, 'email': user.email ?? ''},
    );
    return UserModel.fromSupabase(user);
  }

  /// Registers a new user with Supabase or returns a local demo user.
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (!_supabaseService.isConfigured) {
      throw StateError(AppStrings.genericError);
    }

    final AuthResponse response = await _supabaseService.client!.auth.signUp(
      email: email,
      password: password,
      data: <String, dynamic>{'full_name': name},
    );
    final User? user = response.user;
    if (user == null) {
      throw Exception('User is missing from Supabase response.');
    }
    Helpers.logApiResponse(
      source: 'supabase.auth.signUp',
      data: <String, String>{'user_id': user.id, 'email': user.email ?? ''},
    );
    return UserModel.fromSupabase(user);
  }

  /// Fetches the current signed-in user when available.
  Future<UserModel?> currentUser() async {
    try {
      final User? user = _supabaseService.client?.auth.currentUser;
      return user == null ? null : UserModel.fromSupabase(user);
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to read the current user.',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Sends OTP to the user's phone.
  Future<void> sendOtp({required String phone}) async {
    if (!_supabaseService.isConfigured) {
      throw StateError(AppStrings.genericError);
    }

    await _supabaseService.client!.auth.signInWithOtp(phone: phone);
    Helpers.logApiResponse(
      source: 'supabase.auth.signInWithOtp',
      data: <String, String>{'phone': phone},
    );
  }

  /// Sends OTP to the user's email.
  Future<void> sendOtpEmail({required String email}) async {
    if (!_supabaseService.isConfigured) {
      throw StateError(AppStrings.genericError);
    }

    await _supabaseService.client!.auth.signInWithOtp(email: email);
    Helpers.logApiResponse(
      source: 'supabase.auth.signInWithOtp',
      data: <String, String>{'email': email},
    );
  }

  /// Verifies the OTP and signs in the user.
  Future<UserModel> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    if (!_supabaseService.isConfigured) {
      throw StateError(AppStrings.genericError);
    }

    final AuthResponse response = await _supabaseService.client!.auth.verifyOTP(
      phone: phone,
      token: otp,
      type: OtpType.sms,
    );
    final User? user = response.user;
    if (user == null) {
      throw Exception('User is missing from Supabase response.');
    }
    Helpers.logApiResponse(
      source: 'supabase.auth.verifyOTP',
      data: <String, String>{'user_id': user.id, 'phone': phone},
    );
    return UserModel.fromSupabase(user);
  }

  /// Verifies the email OTP and signs in the user.
  Future<UserModel> verifyOtpEmail({
    required String email,
    required String otp,
  }) async {
    if (!_supabaseService.isConfigured) {
      throw StateError(AppStrings.genericError);
    }

    final AuthResponse response = await _supabaseService.client!.auth.verifyOTP(
      email: email,
      token: otp,
      type: OtpType.email,
    );
    final User? user = response.user;
    if (user == null) {
      throw Exception('User is missing from Supabase response.');
    }
    Helpers.logApiResponse(
      source: 'supabase.auth.verifyOTP',
      data: <String, String>{'user_id': user.id, 'email': email},
    );
    return UserModel.fromSupabase(user);
  }

  /// Signs the active user out from Supabase when configured.
  Future<void> logout() async {
    if (_supabaseService.isConfigured) {
      await _supabaseService.client!.auth.signOut();
      Helpers.logApiResponse(
        source: 'supabase.auth.signOut',
        data: <String, String>{'status': 'signed_out'},
      );
    }
  }
}
