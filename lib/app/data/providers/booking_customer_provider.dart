part of 'booking_provider.dart';

extension BookingCustomerProvider on BookingProvider {
  /// Fetches the current user bookings.
  Future<List<BookingModel>> fetchBookings() async {
    if (!_hasCurrentUser) {
      return <BookingModel>[];
    }
    final List<Map<String, dynamic>> rows = await _client
        .from(SupabaseEndpoints.bookings)
        .select()
        .eq('user_id', _client.auth.currentUser!.id)
        .order('created_at', ascending: false);
    Helpers.logApiResponse(source: 'Bookings.bookings.select', data: rows);
    return rows.map(BookingModel.fromJson).toList();
  }

  /// Fetches the current user rewards summary.
  Future<RewardSummaryModel> fetchRewardSummary() async {
    if (!_hasCurrentUser) {
      return RewardSummaryModel.empty();
    }
    try {
      final Object? response = await _client.rpc(
        SupabaseEndpoints.rewardSummaryRpc,
      );
      final Map<String, dynamic> row = _jsonObject(response);
      Helpers.logApiResponse(
        source: 'Rewards.rpc.${SupabaseEndpoints.rewardSummaryRpc}',
        data: row,
      );
      return row.isEmpty
          ? RewardSummaryModel.empty()
          : RewardSummaryModel.fromJson(row);
    } on PostgrestException catch (error, stackTrace) {
      Helpers.logger.w(
        'Unable to fetch rewards summary.',
        error: error,
        stackTrace: stackTrace,
      );
      return RewardSummaryModel.empty();
    }
  }

  /// Persists a new appointment booking for the current user.
  Future<BookingModel> createBooking(BookingModel booking) async {
    if (!_hasCurrentUser) {
      throw StateError(AppStrings.signInToContinueBooking);
    }
    final Map<String, dynamic> payload = booking.toCreateJson()
      ..['user_id'] = _client.auth.currentUser!.id;
    Helpers.logApiResponse(
      source: 'Appointment.bookings.insert.payload',
      data: payload,
    );
    final Map<String, dynamic> row = await _insertBooking(payload);
    Helpers.logApiResponse(source: 'Appointment.bookings.insert', data: row);
    return BookingModel.fromJson(row);
  }

  /// Updates the payment status for a persisted booking.
  Future<BookingModel> updateBookingPaymentStatus({
    required String bookingId,
    required String paymentStatus,
  }) async {
    if (!_hasCurrentUser) {
      throw StateError(AppStrings.signInToContinueBooking);
    }
    final Map<String, dynamic> row = await _client
        .from(SupabaseEndpoints.bookings)
        .update(<String, String>{'payment_status': paymentStatus})
        .eq('user_id', _client.auth.currentUser!.id)
        .eq('id', bookingId)
        .select()
        .single();
    Helpers.logApiResponse(source: 'Appointment.bookings.update', data: row);
    return BookingModel.fromJson(row);
  }

  /// Updates the Stripe payment intent ID for a persisted booking.
  Future<BookingModel> updateBookingStripeIntentId({
    required String bookingId,
    required String stripePaymentIntentId,
  }) async {
    if (!_hasCurrentUser) {
      throw StateError(AppStrings.signInToContinueBooking);
    }
    final Map<String, dynamic> row = await _client
        .from(SupabaseEndpoints.bookings)
        .update(<String, String>{
          'stripe_payment_intent_id': stripePaymentIntentId,
        })
        .eq('user_id', _client.auth.currentUser!.id)
        .eq('id', bookingId)
        .select()
        .single();
    Helpers.logApiResponse(
      source: 'Appointment.bookings.update.intent',
      data: row,
    );
    return BookingModel.fromJson(row);
  }

  /// Deletes an unpaid booking that was abandoned before payment completed.
  Future<void> deleteBooking(String bookingId) async {
    if (!_hasCurrentUser || bookingId.trim().isEmpty) {
      return;
    }
    await _client
        .from(SupabaseEndpoints.bookings)
        .delete()
        .eq('user_id', _client.auth.currentUser!.id)
        .eq('id', bookingId);
    Helpers.logApiResponse(
      source: 'Appointment.bookings.delete',
      data: <String, String>{'id': bookingId},
    );
  }

  /// Stores the selected customer location for the active user.
  Future<void> saveCustomerLocation(LocationModel location) async {
    if (!_hasCurrentUser ||
        location.latitude == null ||
        location.longitude == null) {
      return;
    }
    final Map<String, dynamic> payload = <String, dynamic>{
      'user_id': _client.auth.currentUser!.id,
      'label': location.subtitle.isEmpty ? location.title : location.subtitle,
      'latitude': location.latitude,
      'longitude': location.longitude,
      'accuracy': 0,
    };
    try {
      await _client
          .from(SupabaseEndpoints.customerLocations)
          .upsert(payload, onConflict: 'user_id');
      Helpers.logApiResponse(
        source: 'PickLocation.customer_locations.upsert',
        data: payload,
      );
    } on PostgrestException catch (error, stackTrace) {
      if (error.code == 'PGRST205') {
        Helpers.logger.w(
          AppStrings.locationSyncUnavailable,
          error: error,
          stackTrace: stackTrace,
        );
        return;
      }
      rethrow;
    }
  }
}
