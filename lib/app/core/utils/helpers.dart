import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';

abstract class Helpers {
  static final Logger logger = Logger();
  static const Duration _pakistanOffset = Duration(hours: 5);
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'en_US',
    symbol: 'Rs',
    decimalDigits: 0,
  );

  /// Formats currency values using the app pricing style.
  static String formatCurrency(num amount) {
    return _currencyFormat.format(amount);
  }

  /// Formats nullable dates for profile detail lists.
  static String formatShortDate(DateTime? date) {
    final DateTime? localDate = toPakistanTime(date);
    if (localDate == null) {
      return '';
    }
    return DateFormat('MMM d, yyyy').format(localDate);
  }

  /// Parses a Supabase UTC timestamp and converts it to Pakistan time.
  static DateTime? parseSupabaseDateTime(Object? value) {
    if (value is DateTime) {
      return toPakistanTime(value);
    }
    final String rawValue = value?.toString().trim() ?? '';
    if (rawValue.isEmpty) {
      return null;
    }
    final DateTime? parsed = DateTime.tryParse(rawValue);
    if (parsed == null) {
      return null;
    }
    final DateTime utcDate = _hasTimezoneOffset(rawValue) || parsed.isUtc
        ? parsed.toUtc()
        : DateTime.utc(
            parsed.year,
            parsed.month,
            parsed.day,
            parsed.hour,
            parsed.minute,
            parsed.second,
            parsed.millisecond,
            parsed.microsecond,
          );
    return toPakistanTime(utcDate);
  }

  /// Serializes a date-time for UTC storage in Supabase.
  static String? toSupabaseIsoString(DateTime? date) {
    return date?.toUtc().toIso8601String();
  }

  /// Converts the provided UTC date to Pakistan time.
  static DateTime? toPakistanTime(DateTime? date) {
    if (date == null) {
      return null;
    }
    final DateTime shifted = date.isUtc ? date.add(_pakistanOffset) : date;
    return DateTime(
      shifted.year,
      shifted.month,
      shifted.day,
      shifted.hour,
      shifted.minute,
      shifted.second,
      shifted.millisecond,
      shifted.microsecond,
    );
  }

  /// Returns the current Pakistan local time derived from UTC.
  static DateTime pakistanNow() {
    return toPakistanTime(DateTime.now().toUtc())!;
  }

  /// Formats a UTC date for display in Pakistan local time.
  static String formatPakistanDateTime(
    DateTime? date, {
    String pattern = 'EEE, MMM d • h:mm a',
  }) {
    final DateTime? localDate = toPakistanTime(date);
    if (localDate == null) {
      return '';
    }
    return DateFormat(pattern).format(localDate);
  }

  /// Returns true when both dates fall on the same Pakistan calendar day.
  static bool isSamePakistanDate(DateTime? left, DateTime? right) {
    final DateTime? leftDate = toPakistanTime(left);
    final DateTime? rightDate = toPakistanTime(right);
    if (leftDate == null || rightDate == null) {
      return false;
    }
    return leftDate.year == rightDate.year &&
        leftDate.month == rightDate.month &&
        leftDate.day == rightDate.day;
  }

  /// Prints API responses in the console for mobile debugging.
  static T logApiResponse<T>({required String source, required T data}) {
    logger.i('API [$source] response: $data');
    return data;
  }

  /// Prints API errors in the console for mobile debugging.
  static void logApiError({
    required String source,
    required Object error,
    StackTrace? stackTrace,
  }) {
    logger.e(
      'API [$source] error: $error',
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Returns a greeting that changes with the current hour.
  static String greetingByHour(String userName) {
    final int hour = DateTime.now().hour;
    final String displayName = userName.trim().isEmpty
        ? AppStrings.guestName
        : userName.trim();
    if (hour < 12) {
      return '$displayName, ${AppStrings.goodMorning}';
    }
    if (hour < 18) {
      return '$displayName, ${AppStrings.goodAfternoon}';
    }
    return '$displayName, ${AppStrings.goodEvening}';
  }

  static bool _hasTimezoneOffset(String value) {
    final String uppercaseValue = value.toUpperCase();
    return uppercaseValue.endsWith('Z') ||
        RegExp(r'[+-]\d{2}:\d{2}$').hasMatch(value) ||
        RegExp(r'[+-]\d{4}$').hasMatch(value);
  }
}
