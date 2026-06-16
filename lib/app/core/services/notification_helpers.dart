import 'package:carwash/app/core/constants/notification_constants.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:flutter/widgets.dart';

enum NotificationInteractionState {
  foreground,
  background,
  terminated,
  unknown,
}

/// Builds a foreground banner string from a push notification payload.
String buildForegroundBanner({required String title, required String body}) {
  return <String>[
    title.trim(),
    body.trim(),
  ].where((String value) => value.isNotEmpty).join('\n');
}

/// Normalizes a OneSignal additional data map into a mutable JSON object.
Map<String, dynamic> normalizeNotificationData(Map<String, dynamic>? data) {
  return data == null ? <String, dynamic>{} : Map<String, dynamic>.from(data);
}

/// Returns a readable label for notification debug logs.
String describeNotificationInteractionState(
  NotificationInteractionState state,
) {
  switch (state) {
    case NotificationInteractionState.foreground:
      return 'foreground';
    case NotificationInteractionState.background:
      return 'background';
    case NotificationInteractionState.terminated:
      return 'terminated';
    case NotificationInteractionState.unknown:
      return 'unknown';
  }
}

/// Returns a readable label for the current Flutter app lifecycle state.
String describeAppLifecycleState(AppLifecycleState? state) {
  return state?.name ?? 'unknown';
}

/// Resolves the most likely app state for a tapped push notification.
NotificationInteractionState resolveNotificationInteractionState({
  required bool isAppReady,
  required bool hasSeenBackgroundStateSinceLaunch,
  AppLifecycleState? currentLifecycleState,
  AppLifecycleState? previousLifecycleState,
}) {
  if (!isAppReady) {
    return NotificationInteractionState.terminated;
  }
  if (_isBackgroundLifecycleState(previousLifecycleState)) {
    return NotificationInteractionState.background;
  }
  if (!hasSeenBackgroundStateSinceLaunch &&
      (previousLifecycleState == null ||
          previousLifecycleState == AppLifecycleState.detached ||
          previousLifecycleState == AppLifecycleState.inactive)) {
    return NotificationInteractionState.terminated;
  }
  if (currentLifecycleState == AppLifecycleState.resumed ||
      currentLifecycleState == AppLifecycleState.inactive) {
    return NotificationInteractionState.foreground;
  }
  return NotificationInteractionState.unknown;
}

/// Resolves a GetX route from the notification payload.
String? resolveNotificationRoute(Map<String, dynamic> data) {
  final Object? rawScreen = data[NotificationConstants.screenKey];
  if (rawScreen == null) {
    final Object? rawType = data[NotificationConstants.notificationTypeKey];
    if (rawType == NotificationConstants.serviceReminderType &&
        readNotificationBookingId(data).isNotEmpty) {
      return AppRoutes.tracking;
    }
  }
  if (rawScreen is! String || rawScreen.trim().isEmpty) {
    return null;
  }

  switch (rawScreen.trim().toLowerCase()) {
    case 'home':
    case AppRoutes.home:
      return AppRoutes.home;
    case 'bookings':
    case AppRoutes.bookings:
      return AppRoutes.bookings;
    case 'tracking':
    case AppRoutes.tracking:
      return AppRoutes.tracking;
    case 'rewards':
    case AppRoutes.rewards:
      return AppRoutes.rewards;
    case 'profile':
    case AppRoutes.profile:
      return AppRoutes.profile;
    default:
      return null;
  }
}

/// Builds route arguments from a push payload.
Map<String, String> buildNotificationArguments(Map<String, dynamic> data) {
  final Map<String, String> arguments = <String, String>{};
  for (final String key in <String>[
    NotificationConstants.bookingIdKey,
    NotificationConstants.notificationTypeKey,
    NotificationConstants.screenKey,
  ]) {
    final Object? value = data[key];
    if (value is String && value.trim().isNotEmpty) {
      arguments[key] = value.trim();
    }
  }
  return arguments;
}

/// Reads the booking identifier from the notification payload.
String readNotificationBookingId(Map<String, dynamic> data) {
  final Object? rawBookingId = data[NotificationConstants.bookingIdKey];
  return rawBookingId is String ? rawBookingId.trim() : '';
}

/// Builds a concise description of the key notification payload values.
String describeNotificationPayload(Map<String, dynamic> data) {
  final List<String> values = <String>[];
  for (final String key in <String>[
    NotificationConstants.bookingIdKey,
    NotificationConstants.notificationTypeKey,
    NotificationConstants.screenKey,
  ]) {
    final Object? value = data[key];
    if (value is String && value.trim().isNotEmpty) {
      values.add('$key=${value.trim()}');
    }
  }
  return values.isEmpty ? 'none' : values.join(', ');
}

/// Masks a OneSignal player identifier before writing it to logs.
String maskNotificationPlayerId(String playerId) {
  if (playerId.length <= 12) {
    return playerId;
  }
  return '${playerId.substring(0, 6)}...${playerId.substring(playerId.length - 6)}';
}

bool _isBackgroundLifecycleState(AppLifecycleState? state) {
  return state == AppLifecycleState.paused || state == AppLifecycleState.hidden;
}
