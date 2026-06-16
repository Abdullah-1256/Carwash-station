import 'package:carwash/app/core/constants/admin_strings.dart';
import 'package:carwash/app/core/constants/supabase_endpoints.dart';
import 'package:carwash/app/core/services/supabase_service.dart';
import 'package:carwash/app/data/models/admin_snapshot_model.dart';
import 'package:carwash/app/data/providers/admin_provider_helpers.dart';
import 'package:carwash/app/data/providers/admin_provider_snapshot_builder.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminProvider {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();
  SupabaseClient get _client => _supabaseService.client!;

  /// Fetches the full admin snapshot needed across the admin panel.
  Future<AdminSnapshotModel> fetchSnapshot() async {
    _requireAuthenticatedSession();
    final List<dynamic> results = await Future.wait<dynamic>(<Future<dynamic>>[
      _client
          .from(SupabaseEndpoints.bookings)
          .select()
          .order('scheduled_at', ascending: false),
      _client
          .from(SupabaseEndpoints.profiles)
          .select()
          .order('created_at', ascending: false),
      _client
          .from(SupabaseEndpoints.payments)
          .select()
          .order('created_at', ascending: false),
      _client.from(SupabaseEndpoints.washers).select().order('name'),
      _client.from(SupabaseEndpoints.services).select().order('name'),
    ]);
    final List<Map<String, dynamic>> bookingRows = supabaseRows(results[0]);
    final List<Map<String, dynamic>> profileRows = supabaseRows(results[1]);
    final List<Map<String, dynamic>> paymentRows = supabaseRows(results[2]);
    final List<Map<String, dynamic>> washerRows = supabaseRows(results[3]);
    final List<Map<String, dynamic>> serviceRows = supabaseRows(results[4]);
    return buildAdminSnapshot(
      bookingRows: bookingRows,
      profileRows: profileRows,
      paymentRows: paymentRows,
      washerRows: washerRows,
      serviceRows: serviceRows,
    );
  }

  /// Updates an admin booking status.
  Future<void> updateBookingStatus({
    required String bookingId,
    required String status,
  }) async {
    _requireAuthenticatedSession();
    await _client
        .from(SupabaseEndpoints.bookings)
        .update(<String, String>{'status': status})
        .eq('id', bookingId);
  }

  /// Assigns or clears a washer on the selected booking.
  Future<void> assignWasher({
    required String bookingId,
    required String? washerId,
  }) async {
    _requireAuthenticatedSession();
    await _client
        .from(SupabaseEndpoints.bookings)
        .update(<String, dynamic>{
          'washer_id': washerId == null || washerId.trim().isEmpty
              ? null
              : washerId,
        })
        .eq('id', bookingId);
  }

  void _requireAuthenticatedSession() {
    if (!_supabaseService.isConfigured || _supabaseService.client == null) {
      throw StateError(AdminStrings.loadError);
    }
    if (_client.auth.currentUser == null) {
      throw StateError(AdminStrings.accessDenied);
    }
  }
}
