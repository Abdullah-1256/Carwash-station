import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/admin_booking_model.dart';
import 'package:carwash/app/data/models/admin_dashboard_stats_model.dart';
import 'package:carwash/app/data/models/admin_payment_model.dart';

AdminDashboardStatsModel buildAdminStats(
  List<AdminBookingModel> bookings,
  List<AdminPaymentModel> payments,
) {
  final DateTime now = Helpers.pakistanNow();
  final int pending = bookings.where((AdminBookingModel item) {
    final String status = item.status.trim().toLowerCase();
    return status == 'pending' || status == 'upcoming';
  }).length;
  final int confirmed = bookings.where((AdminBookingModel item) {
    return item.status.trim().toLowerCase() == 'confirmed';
  }).length;
  final int cancelled = bookings.where((AdminBookingModel item) {
    return item.status.trim().toLowerCase() == 'cancelled';
  }).length;
  final int today = bookings.where((AdminBookingModel item) {
    return Helpers.isSamePakistanDate(item.scheduledAt, now);
  }).length;
  final double revenue = payments.fold<double>(0, (
    double total,
    AdminPaymentModel item,
  ) {
    return isSuccessfulPaymentStatus(item.status) ? total + item.amount : total;
  });
  return AdminDashboardStatsModel(
    totalBookings: bookings.length,
    pendingBookings: pending,
    confirmedBookings: confirmed,
    cancelledBookings: cancelled,
    todaysBookings: today,
    totalRevenue: revenue,
  );
}

bool isSuccessfulPaymentStatus(String status) {
  return const <String>{
    'paid',
    'completed',
    'success',
    'successful',
  }.contains(status.trim().toLowerCase());
}

DateTime? parseAdminScheduledAt(Map<String, dynamic> row) {
  return Helpers.parseSupabaseDateTime(row['scheduled_at']) ??
      Helpers.parseSupabaseDateTime(row['service_datetime']);
}

DateTime? parseAdminDateTime(Object? value) {
  return Helpers.parseSupabaseDateTime(value);
}

List<Map<String, dynamic>> supabaseRows(Object? response) {
  final List<dynamic> rows = response as List<dynamic>? ?? <dynamic>[];
  return rows.map((dynamic item) {
    return Map<String, dynamic>.from(item as Map<dynamic, dynamic>);
  }).toList();
}
