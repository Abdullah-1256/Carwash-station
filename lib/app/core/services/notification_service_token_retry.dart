part of 'notification_service.dart';

const int _notificationPlayerIdAttempts = 6;
const Duration _notificationPlayerIdRetryDelay = Duration(seconds: 2);
const Duration _notificationPlayerIdResyncDelay = Duration(seconds: 10);

extension NotificationServiceTokenRetry on NotificationService {
  Future<String?> _resolveOneSignalPlayerId() async {
    for (int attempt = 1; attempt <= _notificationPlayerIdAttempts; attempt++) {
      final String? playerId = OneSignal.User.pushSubscription.id?.trim();
      if (playerId != null && playerId.isNotEmpty) {
        return playerId;
      }
      Helpers.logger.i(
        'Waiting for OneSignal to assign a player ID '
        '(attempt $attempt/$_notificationPlayerIdAttempts).',
      );
      if (attempt < _notificationPlayerIdAttempts) {
        await Future<void>.delayed(_notificationPlayerIdRetryDelay);
      }
    }
    return null;
  }

  void _scheduleTokenRetry() {
    _playerIdRetryTimer?.cancel();
    _playerIdRetryTimer = Timer(_notificationPlayerIdResyncDelay, () {
      unawaited(syncToken());
    });
  }
}
