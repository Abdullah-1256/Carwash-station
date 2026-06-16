part of 'booking_provider.dart';

extension BookingCustomerProviderInsert on BookingProvider {
  static const List<String> _legacyOptionalColumns = <String>[
    'schedule',
    'scheduled_at',
    'payment_status',
    'payment_method_id',
    'vehicle_plate',
    'notes',
    'latitude',
    'longitude',
  ];
  static const List<String> _serviceColumns = <String>[
    'service_name',
    'service_date',
    'service_time',
    'service_datetime',
  ];

  Future<Map<String, dynamic>> _insertBooking(
    Map<String, dynamic> payload,
  ) async {
    try {
      return await _client
          .from(SupabaseEndpoints.bookings)
          .insert(payload)
          .select()
          .single();
    } on PostgrestException catch (error, stackTrace) {
      final Map<String, dynamic> compatiblePayload = _compatibleBookingPayload(
        payload,
        error,
      );
      if (compatiblePayload.length == payload.length) {
        Helpers.logger.e(
          'Unable to insert booking.',
          error: error,
          stackTrace: stackTrace,
        );
        rethrow;
      }
      Helpers.logger.w(
        'Retrying booking insert with a schema-compatible payload.',
        error: error,
        stackTrace: stackTrace,
      );
      return _client
          .from(SupabaseEndpoints.bookings)
          .insert(compatiblePayload)
          .select()
          .single();
    }
  }

  Map<String, dynamic> _compatibleBookingPayload(
    Map<String, dynamic> payload,
    PostgrestException error,
  ) {
    final String message =
        '${error.code} ${error.message} ${error.details ?? ''} ${error.hint ?? ''}'
            .toLowerCase();
    final Map<String, dynamic> compatiblePayload = Map<String, dynamic>.from(
      payload,
    );
    final bool requiresLegacySchedule = _requiresLegacySchedule(
      message,
      compatiblePayload,
    );
    if (requiresLegacySchedule) {
      compatiblePayload['schedule'] = _scheduleLabelFromPayload(payload);
    }
    final Set<String> missingColumns = <String>{};
    for (final String column in _legacyOptionalColumns) {
      if (requiresLegacySchedule && column == 'schedule') {
        continue;
      }
      if (message.contains(column)) {
        missingColumns.add(column);
      }
    }
    for (final String column in _serviceColumns) {
      if (message.contains(column)) {
        missingColumns.addAll(_serviceColumns);
        break;
      }
    }
    for (final String column in missingColumns) {
      compatiblePayload.remove(column);
    }
    return compatiblePayload;
  }

  bool _requiresLegacySchedule(String message, Map<String, dynamic> payload) {
    return !payload.containsKey('schedule') &&
        message.contains('schedule') &&
        (message.contains('null value') ||
            message.contains('not-null') ||
            message.contains('violates not-null constraint'));
  }

  String _scheduleLabelFromPayload(Map<String, dynamic> payload) {
    final DateTime? scheduledAt = Helpers.parseSupabaseDateTime(
      payload['scheduled_at'],
    );
    if (scheduledAt == null) {
      return '';
    }
    return BookingScheduleParser.formatLabel(scheduledAt);
  }
}
