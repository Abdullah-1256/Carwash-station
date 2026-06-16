import 'dart:async';

import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/constants/notification_constants.dart';
import 'package:carwash/app/core/services/auth_service.dart';
import 'package:carwash/app/core/services/notification_helpers.dart';
import 'package:carwash/app/core/services/storage_service.dart';
import 'package:carwash/app/core/services/supabase_service.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'notification_service_device_sync.dart';
part 'notification_service_handlers.dart';
part 'notification_service_token_retry.dart';

class NotificationService extends GetxService with WidgetsBindingObserver {
  final RxBool hasPermission = false.obs;
  final RxnString currentPlayerId = RxnString();
  late final StorageService _storageService;
  late final SupabaseService _supabaseService;
  late final AuthService _authService;
  Timer? _playerIdRetryTimer;
  bool _isReady = false;
  bool _isSyncingPlayerId = false;
  bool _isAppReady = false;
  bool _hasSeenBackgroundStateSinceLaunch = false;
  AppLifecycleState? _currentLifecycleState;
  AppLifecycleState? _previousLifecycleState;
  String? _pendingNotificationRoute;
  Map<String, String> _pendingNotificationArguments = <String, String>{};
  NotificationInteractionState _pendingNotificationState =
      NotificationInteractionState.unknown;

  /// Returns true once deep-link navigation can run safely.
  bool get isAppReady => _isAppReady;

  /// Initializes OneSignal, notification listeners, and player syncing.
  Future<NotificationService> init() async {
    _storageService = Get.find<StorageService>();
    _supabaseService = Get.find<SupabaseService>();
    _authService = Get.find<AuthService>();
    currentPlayerId.value = _storageService.read(
      NotificationConstants.playerIdKey,
    );
    final String appId = dotenv.env[AppStrings.oneSignalAppIdEnv]?.trim() ?? '';
    if (appId.isEmpty) {
      Helpers.logger.w(
        'OneSignal is not configured. Missing ONESIGNAL_APP_ID.',
      );
      return this;
    }

    if (kDebugMode) {
      OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
      Helpers.logger.w(
        'OneSignal terminated-notification tap testing is unreliable in '
        'Flutter debug mode. Verify on a release build on a physical device.',
      );
    }
    await OneSignal.initialize(appId);
    _isReady = true;
    _currentLifecycleState = WidgetsBinding.instance.lifecycleState;
    WidgetsBinding.instance.addObserver(this);
    Helpers.logger.i(
      'Notification service initialized. '
      'appLifecycle=${describeAppLifecycleState(_currentLifecycleState)}',
    );
    _bindListeners();
    await _loginCurrentUserToOneSignal();
    hasPermission.value =
        OneSignal.Notifications.permission ||
        await OneSignal.Notifications.requestPermission(false);
    await syncToken();
    return this;
  }

  /// Fetches the active OneSignal player identifier and syncs it to Supabase.
  Future<void> syncToken() async {
    if (!_isReady || _isSyncingPlayerId) {
      return;
    }
    _isSyncingPlayerId = true;
    try {
      await _loginCurrentUserToOneSignal();
      final String? playerId = await _resolveOneSignalPlayerId();
      if (playerId == null || playerId.isEmpty) {
        _scheduleTokenRetry();
        return;
      }
      _playerIdRetryTimer?.cancel();
      await _storePlayerId(playerId);
      await _syncTokenToCurrentUser(playerId);
    } finally {
      _isSyncingPlayerId = false;
    }
  }

  /// Detaches the active OneSignal player identifier from the current user.
  Future<void> detachTokenFromUser() async {
    if (!_isReady) {
      return;
    }
    await _removeTokenFromCurrentUser(currentPlayerId.value ?? '');
    await OneSignal.logout();
  }

  void _bindListeners() {
    OneSignal.User.pushSubscription.addObserver(_handlePushSubscriptionChange);
    OneSignal.Notifications.addClickListener(_handleNotificationClick);
    OneSignal.Notifications.addForegroundWillDisplayListener(
      _handleForegroundNotification,
    );
    OneSignal.Notifications.addPermissionObserver(_handlePermissionChange);
  }

  Future<void> _handlePushSubscriptionChange(
    OSPushSubscriptionChangedState state,
  ) async {
    _playerIdRetryTimer?.cancel();
    final String nextPlayerId = state.current.id?.trim() ?? '';
    if (nextPlayerId.isEmpty) {
      _scheduleTokenRetry();
      return;
    }
    await _storePlayerId(nextPlayerId);
    await _syncTokenToCurrentUser(nextPlayerId);
  }

  @override
  /// Tracks lifecycle changes for notification debugging and routing.
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _trackLifecycleChange(state);
  }

  Future<void> _storePlayerId(String playerId) async {
    if (currentPlayerId.value != playerId) {
      currentPlayerId.value = playerId;
      await _storageService.write(NotificationConstants.playerIdKey, playerId);
    }
    Helpers.logger.i(
      'OneSignal player ID is ready: ${maskNotificationPlayerId(playerId)}',
    );
  }

  @override
  /// Cancels notification observers and retry timers.
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    OneSignal.User.pushSubscription.removeObserver(
      _handlePushSubscriptionChange,
    );
    OneSignal.Notifications.removeClickListener(_handleNotificationClick);
    OneSignal.Notifications.removeForegroundWillDisplayListener(
      _handleForegroundNotification,
    );
    OneSignal.Notifications.removePermissionObserver(_handlePermissionChange);
    _playerIdRetryTimer?.cancel();
    super.onClose();
  }
}
