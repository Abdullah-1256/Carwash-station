import 'package:carwash/app/core/utils/helpers.dart';
import 'package:intl/intl.dart';

abstract class BookingScheduleParser {
  static const List<String> _patterns = <String>[
    'EEE, MMM d • h:mm a',
    'EEE, MMM d, h:mm a',
    'MMM d • h:mm a',
    'MMM d, h:mm a',
  ];

  /// Parses a booking schedule label into a local date-time when possible.
  static DateTime? tryParse(String schedule, {DateTime? reference}) {
    final String normalized = schedule.trim();
    if (normalized.isEmpty) {
      return null;
    }
    final DateTime now = reference ?? DateTime.now();
    final DateTime? relativeDate = _parseRelativeLabel(
      schedule: normalized,
      reference: now,
    );
    if (relativeDate != null) {
      return relativeDate;
    }
    for (final String pattern in _patterns) {
      try {
        final DateTime parsed = DateFormat(pattern).parseStrict(normalized);
        return _resolveYear(parsed: parsed, reference: now);
      } catch (_) {
        continue;
      }
    }
    return null;
  }

  /// Formats a schedule timestamp into the label used by the UI.
  static String formatLabel(DateTime scheduledAt) {
    final DateTime localScheduledAt =
        Helpers.toPakistanTime(scheduledAt) ?? scheduledAt;
    return DateFormat('EEE, MMM d • h:mm a').format(localScheduledAt);
  }

  /// Returns true when the booking time is already in the past.
  static bool isExpired(String schedule, {DateTime? reference}) {
    final DateTime? scheduledAt = tryParse(schedule, reference: reference);
    if (scheduledAt == null) {
      return false;
    }
    final DateTime now = reference ?? DateTime.now();
    return !scheduledAt.isAfter(now);
  }

  static DateTime? _parseRelativeLabel({
    required String schedule,
    required DateTime reference,
  }) {
    final List<String> parts = schedule.split(',');
    if (parts.length != 2) {
      return null;
    }
    final DateTime? time = _parseTime(
      timeLabel: parts.last.trim(),
      reference: reference,
    );
    if (time == null) {
      return null;
    }
    final String dayLabel = parts.first.trim().toLowerCase();
    final DateTime? day = switch (dayLabel) {
      'today' => DateTime(reference.year, reference.month, reference.day),
      'tomorrow' => DateTime(
        reference.year,
        reference.month,
        reference.day + 1,
      ),
      _ => null,
    };
    if (day == null) {
      return null;
    }
    return DateTime(day.year, day.month, day.day, time.hour, time.minute);
  }

  static DateTime? _parseTime({
    required String timeLabel,
    required DateTime reference,
  }) {
    try {
      final DateTime parsed = DateFormat('h:mm a').parseStrict(timeLabel);
      return DateTime(
        reference.year,
        reference.month,
        reference.day,
        parsed.hour,
        parsed.minute,
      );
    } catch (_) {
      return null;
    }
  }

  static DateTime _resolveYear({
    required DateTime parsed,
    required DateTime reference,
  }) {
    DateTime candidate = DateTime(
      reference.year,
      parsed.month,
      parsed.day,
      parsed.hour,
      parsed.minute,
    );
    if (candidate.isBefore(reference.subtract(const Duration(days: 30)))) {
      candidate = DateTime(
        reference.year + 1,
        parsed.month,
        parsed.day,
        parsed.hour,
        parsed.minute,
      );
    }
    return candidate;
  }
}
