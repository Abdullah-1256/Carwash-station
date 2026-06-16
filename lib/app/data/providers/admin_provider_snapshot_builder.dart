import 'package:carwash/app/data/models/admin_booking_model.dart';
import 'package:carwash/app/data/models/admin_payment_model.dart';
import 'package:carwash/app/data/models/admin_snapshot_model.dart';
import 'package:carwash/app/data/models/admin_user_summary_model.dart';
import 'package:carwash/app/data/models/admin_washer_model.dart';
import 'package:carwash/app/data/models/service_model.dart';
import 'package:carwash/app/data/models/user_model.dart';
import 'package:carwash/app/data/providers/admin_provider_helpers.dart';

/// Builds the full admin snapshot from raw Supabase rows.
AdminSnapshotModel buildAdminSnapshot({
  required List<Map<String, dynamic>> bookingRows,
  required List<Map<String, dynamic>> profileRows,
  required List<Map<String, dynamic>> paymentRows,
  required List<Map<String, dynamic>> washerRows,
  required List<Map<String, dynamic>> serviceRows,
}) {
  final Map<String, UserModel> usersById = <String, UserModel>{
    for (final Map<String, dynamic> row in profileRows)
      (row['id'] as String? ?? ''): UserModel.fromJson(row),
  };
  final Map<String, ServiceModel> servicesByName = <String, ServiceModel>{
    for (final Map<String, dynamic> row in serviceRows)
      _serviceKey(row['name'] as String? ?? ''): ServiceModel.fromJson(row),
  };
  final List<AdminWasherModel> washers = washerRows
      .map(AdminWasherModel.fromJson)
      .toList();
  final Map<String, AdminWasherModel> washersById =
      <String, AdminWasherModel>{
        for (final AdminWasherModel washer in washers) washer.id: washer,
      };
  final Map<String, List<Map<String, dynamic>>> paymentsByBookingId =
      <String, List<Map<String, dynamic>>>{};
  for (final Map<String, dynamic> row in paymentRows) {
    final String bookingId = row['booking_id'] as String? ?? '';
    paymentsByBookingId
        .putIfAbsent(bookingId, () => <Map<String, dynamic>>[])
        .add(row);
  }
  final List<AdminBookingModel> bookings = bookingRows.map((
    Map<String, dynamic> row,
  ) {
    final UserModel user =
        usersById[row['user_id'] as String? ?? ''] ?? UserModel.empty();
    final List<Map<String, dynamic>> bookingPayments =
        paymentsByBookingId[row['id'] as String? ?? ''] ??
        <Map<String, dynamic>>[];
    final Map<String, dynamic>? latestPayment = bookingPayments.isEmpty
        ? null
        : bookingPayments.first;
    final ServiceModel? service =
        servicesByName[_serviceKey(row['service_name'] as String? ?? '')];
    return AdminBookingModel(
      id: row['id'] as String? ?? '',
      userId: row['user_id'] as String? ?? '',
      customerName: user.name,
      customerEmail: user.email,
      customerPhone: user.phone,
      serviceName: row['service_name'] as String? ?? service?.name ?? '',
      status: row['status'] as String? ?? '',
      paymentStatus:
          latestPayment?['status'] as String? ??
          row['payment_status'] as String? ??
          '',
      paymentMethod: latestPayment?['payment_method'] as String? ?? '',
      address: row['address'] as String? ?? '',
      vehicle: row['vehicle'] as String? ?? '',
      vehiclePlate: row['vehicle_plate'] as String? ?? '',
      washerId: row['washer_id'] as String? ?? '',
      washerName: washersById[row['washer_id'] as String? ?? '']?.name ?? '',
      packageId: row['package_id'] as String? ?? '',
      price: _resolveBookingAmount(service: service, latestPayment: latestPayment),
      stripePaymentIntentId:
          latestPayment?['stripe_payment_intent_id'] as String? ??
          latestPayment?['payment_intent_id'] as String? ??
          row['stripe_payment_intent_id'] as String? ??
          '',
      scheduledAt: parseAdminScheduledAt(row),
      createdAt: parseAdminDateTime(row['created_at']),
      paymentDate: parseAdminDateTime(latestPayment?['created_at']),
    );
  }).toList();
  final Map<String, AdminBookingModel> bookingsById =
      <String, AdminBookingModel>{
        for (final AdminBookingModel booking in bookings) booking.id: booking,
      };
  final List<AdminPaymentModel> payments = paymentRows.map((
    Map<String, dynamic> row,
  ) {
    final AdminBookingModel? booking =
        bookingsById[row['booking_id'] as String? ?? ''];
    final UserModel? user =
        usersById[row['user_id'] as String? ?? ''] ??
        usersById[booking?.userId ?? ''];
    return AdminPaymentModel(
      id: row['id'] as String? ?? '',
      bookingId: row['booking_id'] as String? ?? '',
      customerName: booking?.customerName ?? user?.name ?? '',
      customerEmail: booking?.customerEmail ?? user?.email ?? '',
      amount: (row['amount'] as num? ?? 0).toDouble(),
      paymentMethod:
          row['payment_method'] as String? ?? booking?.paymentMethod ?? '',
      status: row['status'] as String? ?? booking?.paymentStatus ?? '',
      serviceName: booking?.serviceName ?? '',
      stripePaymentIntentId:
          row['stripe_payment_intent_id'] as String? ??
          row['payment_intent_id'] as String? ??
          booking?.stripePaymentIntentId ??
          '',
      createdAt: parseAdminDateTime(row['created_at']),
      scheduledAt: booking?.scheduledAt,
    );
  }).toList();
  final Map<String, int> bookingTotals = <String, int>{};
  for (final AdminBookingModel booking in bookings) {
    bookingTotals[booking.userId] = (bookingTotals[booking.userId] ?? 0) + 1;
  }
  final List<AdminUserSummaryModel> users = usersById.values
      .where((UserModel user) => user.role.trim().toLowerCase() != 'admin')
      .map((UserModel user) {
        return AdminUserSummaryModel(
          id: user.id,
          name: user.name,
          email: user.email,
          phone: user.phone,
          role: user.role,
          avatarUrl: user.avatarUrl,
          totalBookings: bookingTotals[user.id] ?? 0,
          joinedAt: user.createdAt,
        );
      })
      .toList()
    ..sort((AdminUserSummaryModel left, AdminUserSummaryModel right) {
      return (right.joinedAt ?? DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(left.joinedAt ?? DateTime.fromMillisecondsSinceEpoch(0));
    });
  return AdminSnapshotModel(
    stats: buildAdminStats(bookings, payments),
    bookings: bookings,
    users: users,
    payments: payments,
    washers: washers,
  );
}

double _resolveBookingAmount({
  required ServiceModel? service,
  required Map<String, dynamic>? latestPayment,
}) {
  final double paidAmount = (latestPayment?['amount'] as num? ?? 0).toDouble();
  if (paidAmount > 0) {
    return paidAmount;
  }
  return service?.price ?? 0;
}

String _serviceKey(String value) {
  return value.trim().toLowerCase();
}
