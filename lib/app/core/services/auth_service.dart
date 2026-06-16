import 'dart:async';

import 'package:carwash/app/core/constants/supabase_endpoints.dart';
import 'package:carwash/app/core/services/notification_service.dart';
import 'package:carwash/app/core/services/storage_service.dart';
import 'package:carwash/app/core/services/supabase_service.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/user_model.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService extends GetxService {
  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  late final StorageService _storageService;
  late final SupabaseService _supabaseService;
  StreamSubscription<AuthState>? _authSubscription;

  /// Returns true when the user model has been populated.
  bool get isAuthenticated {
    if (_supabaseService.isConfigured) {
      final SupabaseClient? client = _supabaseService.client;
      return client?.auth.currentUser != null &&
          client?.auth.currentSession != null;
    }
    return currentUser.value != null;
  }

  /// Returns true when the active user can access admin routes.
  bool get isAdmin => currentUser.value?.isAdmin ?? false;

  /// Returns the authenticated route for the current user.
  String get authenticatedRoute {
    return isAdmin ? AppRoutes.adminDashboard : AppRoutes.home;
  }

  /// Initializes the auth state from Supabase or stored data.
  Future<AuthService> init() async {
    _storageService = Get.find<StorageService>();
    _supabaseService = Get.find<SupabaseService>();
    await syncSession();
    final SupabaseClient? client = _supabaseService.client;
    if (client != null) {
      _authSubscription = client.auth.onAuthStateChange.listen((
        AuthState state,
      ) async {
        await syncSession(session: state.session);
      });
    }

    return this;
  }

  /// Synchronizes the in-memory auth state with the active session.
  Future<void> syncSession({Session? session}) async {
    if (!_supabaseService.isConfigured) {
      return;
    }
    final SupabaseClient? client = _supabaseService.client;
    final Session? activeSession = session ?? client?.auth.currentSession;
    final User? user = client?.auth.currentUser;
    if (user == null || activeSession == null) {
      currentUser.value = null;
      await _storageService.remove('access_token');
      return;
    }
    currentUser.value = await _resolveUserModel(user);
    await _storageService.write('access_token', activeSession.accessToken);
    if (Get.isRegistered<NotificationService>()) {
      unawaited(Get.find<NotificationService>().syncToken());
    }
  }

  /// Stores the active user in memory for UI consumption.
  void setUser(UserModel user) {
    currentUser.value = user;
  }

  /// Clears the active auth session.
  Future<void> clear() async {
    currentUser.value = null;
    await _storageService.remove('access_token');
  }

  @override
  /// Releases the auth session listener.
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }

  Future<UserModel> _resolveUserModel(User user) async {
    final SupabaseClient? client = _supabaseService.client;
    if (client == null) {
      return UserModel.fromSupabase(user);
    }
    try {
      final Map<String, dynamic>? row = await client
          .from(SupabaseEndpoints.profiles)
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (row != null && row.isNotEmpty) {
        return UserModel.fromJson(row);
      }
    } catch (error, stackTrace) {
      Helpers.logger.w(
        'Unable to load the authenticated profile from Supabase.',
        error: error,
        stackTrace: stackTrace,
      );
    }
    return UserModel.fromSupabase(user);
  }
}
