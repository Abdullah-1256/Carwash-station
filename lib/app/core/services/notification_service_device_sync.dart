part of 'notification_service.dart';

extension NotificationServiceDeviceSync on NotificationService {
  Future<void> _syncTokenToCurrentUser(String playerId) async {
    if (!_supabaseService.isConfigured || !_authService.isAuthenticated) {
      return;
    }
    final SupabaseClient? client = _supabaseService.client;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return;
    }

    final Map<String, dynamic> metadata = Map<String, dynamic>.from(
      user.userMetadata ?? <String, dynamic>{},
    );
    if ((metadata[NotificationConstants.playerIdKey] as String? ?? '').trim() ==
        playerId) {
      return;
    }

    metadata[NotificationConstants.playerIdKey] = playerId;
    try {
      await client.auth.updateUser(UserAttributes(data: metadata));
      Helpers.logger.i('Synced OneSignal player ID to Supabase auth metadata.');
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to sync the OneSignal player ID to Supabase.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _removeTokenFromCurrentUser(String playerId) async {
    if (playerId.trim().isEmpty ||
        !_supabaseService.isConfigured ||
        !_authService.isAuthenticated) {
      return;
    }
    final SupabaseClient? client = _supabaseService.client;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return;
    }

    final Map<String, dynamic> metadata = Map<String, dynamic>.from(
      user.userMetadata ?? <String, dynamic>{},
    );
    metadata[NotificationConstants.playerIdKey] = '';
    try {
      await client.auth.updateUser(UserAttributes(data: metadata));
      Helpers.logger.i(
        'Removed the OneSignal player ID from Supabase auth metadata.',
      );
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to detach the OneSignal player ID from the active user.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _loginCurrentUserToOneSignal() async {
    if (!_supabaseService.isConfigured || !_authService.isAuthenticated) {
      return;
    }
    final SupabaseClient? client = _supabaseService.client;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return;
    }
    try {
      await OneSignal.login(user.id);
    } catch (error, stackTrace) {
      Helpers.logger.w(
        'Unable to link the current user to OneSignal.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
