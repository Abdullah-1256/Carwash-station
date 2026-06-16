part of 'notification_service.dart';

extension NotificationServiceHandlers on NotificationService {
  /// Marks the root navigator as ready for notification-driven navigation.
  void markAppReady() {
    if (_isAppReady) {
      return;
    }
    _isAppReady = true;
    Helpers.logger.i('Notification navigation is ready.');
    _flushPendingNotificationNavigation();
  }

  void _handleNotificationClick(OSNotificationClickEvent event) {
    final Map<String, dynamic> data = normalizeNotificationData(
      event.notification.additionalData,
    );
    final NotificationInteractionState interactionState =
        resolveNotificationInteractionState(
          isAppReady: _isAppReady,
          hasSeenBackgroundStateSinceLaunch: _hasSeenBackgroundStateSinceLaunch,
          currentLifecycleState: _currentLifecycleState,
          previousLifecycleState: _previousLifecycleState,
        );
    Helpers.logger.i(
      '[Push][tap][${describeNotificationInteractionState(interactionState)}] '
      'id=${event.notification.notificationId} '
      'title="${event.notification.title ?? ''}" '
      'payload=${describeNotificationPayload(data)}',
    );
    _openNotificationRoute(data, interactionState: interactionState);
  }

  void _handleForegroundNotification(OSNotificationWillDisplayEvent event) {
    final Map<String, dynamic> data = normalizeNotificationData(
      event.notification.additionalData,
    );
    Helpers.logger.i(
      '[Push][received][foreground] '
      'id=${event.notification.notificationId} '
      'title="${event.notification.title ?? ''}" '
      'payload=${describeNotificationPayload(data)}',
    );
    final String bannerMessage = buildForegroundBanner(
      title: event.notification.title ?? '',
      body: event.notification.body ?? '',
    );
    if (bannerMessage.isNotEmpty) {
      AppSnackbar.info(bannerMessage);
    }
  }

  Future<void> _handlePermissionChange(bool permission) async {
    hasPermission.value = permission;
    Helpers.logger.i(
      'Push permission changed: ${permission ? 'granted' : 'denied'}.',
    );
    if (permission) {
      await syncToken();
    }
  }

  void _openNotificationRoute(
    Map<String, dynamic> data, {
    required NotificationInteractionState interactionState,
  }) {
    final String? route = resolveNotificationRoute(data);
    if (route == null) {
      Helpers.logger.w(
        '[Push][navigation][ignored] '
        'No route matched payload=${describeNotificationPayload(data)}',
      );
      return;
    }
    final Map<String, String> arguments = buildNotificationArguments(data);
    if (!_isAppReady || Get.key.currentState == null) {
      _pendingNotificationRoute = route;
      _pendingNotificationArguments = Map<String, String>.from(arguments);
      _pendingNotificationState = interactionState;
      Helpers.logger.i(
        '[Push][navigation][queued] route=$route args=$arguments',
      );
      return;
    }
    _navigateToNotificationRoute(
      route: route,
      arguments: arguments,
      interactionState: interactionState,
    );
  }

  void _flushPendingNotificationNavigation() {
    final String? route = _pendingNotificationRoute;
    if (route == null || Get.key.currentState == null) {
      return;
    }
    final Map<String, String> arguments = Map<String, String>.from(
      _pendingNotificationArguments,
    );
    final NotificationInteractionState interactionState =
        _pendingNotificationState;
    _pendingNotificationRoute = null;
    _pendingNotificationArguments = <String, String>{};
    _pendingNotificationState = NotificationInteractionState.unknown;
    _navigateToNotificationRoute(
      route: route,
      arguments: arguments,
      interactionState: interactionState,
    );
  }

  void _navigateToNotificationRoute({
    required String route,
    required Map<String, String> arguments,
    required NotificationInteractionState interactionState,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.currentRoute == route && arguments.isEmpty) {
        Helpers.logger.i(
          '[Push][navigation][skipped] route=$route reason=already_open',
        );
        return;
      }
      Helpers.logger.i(
        '[Push][navigation][${describeNotificationInteractionState(interactionState)}] '
        'route=$route args=$arguments',
      );
      if (interactionState == NotificationInteractionState.terminated &&
          Get.currentRoute == AppRoutes.splash) {
        Get.offAllNamed(route, arguments: arguments.isEmpty ? null : arguments);
        return;
      }
      Get.toNamed(route, arguments: arguments.isEmpty ? null : arguments);
    });
  }

  void _trackLifecycleChange(AppLifecycleState state) {
    _previousLifecycleState = _currentLifecycleState;
    _currentLifecycleState = state;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _hasSeenBackgroundStateSinceLaunch = true;
    }
    Helpers.logger.i(
      'App lifecycle changed: '
      '${describeAppLifecycleState(_previousLifecycleState)} -> '
      '${describeAppLifecycleState(_currentLifecycleState)}',
    );
    _flushPendingNotificationNavigation();
  }
}
