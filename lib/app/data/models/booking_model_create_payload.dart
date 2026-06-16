import 'package:carwash/app/data/models/booking_model.dart';
import 'package:carwash/app/core/utils/booking_schedule_parser.dart';
import 'package:intl/intl.dart';

extension BookingModelCreatePayload on BookingModel {
  static final DateFormat _serviceDateFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _serviceTimeFormat = DateFormat('HH:mm:ss');
  static final DateFormat _serviceDateTimeFormat = DateFormat(
    "yyyy-MM-dd'T'HH:mm:ss",
  );

  /// Serializes the booking for Supabase insertion.
  Map<String, dynamic> toCreateJson() {
    final Map<String, dynamic> data = toJson()
      ..remove('id')
      ..remove('created_at')
      ..remove('notification_sent')
      ..remove('notification_sent_at');
    data['amount'] = amount.round();
    final DateTime? scheduled = scheduledAt;
    if (scheduled != null) {
      final DateTime scheduledUtc = scheduled.isUtc
          ? scheduled
          : scheduled.toUtc();
      data
        ..['schedule'] = _scheduleLabel(data['schedule'] as String?, scheduled)
        ..['scheduled_at'] = scheduledUtc.toIso8601String()
        ..['service_date'] = _serviceDateFormat.format(scheduledUtc)
        ..['service_time'] = _serviceTimeFormat.format(scheduledUtc)
        ..['service_datetime'] = _serviceDateTimeFormat.format(scheduledUtc);
    }
    const Set<String> optionalStringKeys = <String>{
      'package_id',
      'payment_method_id',
      'payment_status',
      'service_name',
      'vehicle_plate',
      'notes',
      'stripe_payment_intent_id',
    };
    data.removeWhere((String key, dynamic value) {
      if (value == null) {
        return true;
      }
      return optionalStringKeys.contains(key) &&
          value is String &&
          value.trim().isEmpty;
    });
    return data;
  }

  String _scheduleLabel(String? currentLabel, DateTime scheduled) {
    final String normalizedLabel = currentLabel?.trim() ?? '';
    if (normalizedLabel.isNotEmpty) {
      return normalizedLabel;
    }
    return BookingScheduleParser.formatLabel(scheduled);
  }
}
