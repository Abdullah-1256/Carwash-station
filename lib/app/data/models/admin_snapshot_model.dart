import 'package:carwash/app/data/models/admin_booking_model.dart';
import 'package:carwash/app/data/models/admin_dashboard_stats_model.dart';
import 'package:carwash/app/data/models/admin_payment_model.dart';
import 'package:carwash/app/data/models/admin_user_summary_model.dart';
import 'package:carwash/app/data/models/admin_washer_model.dart';
import 'package:equatable/equatable.dart';

class AdminSnapshotModel extends Equatable {
  const AdminSnapshotModel({
    required this.stats,
    required this.bookings,
    required this.users,
    required this.payments,
    required this.washers,
  });

  final AdminDashboardStatsModel stats;
  final List<AdminBookingModel> bookings;
  final List<AdminUserSummaryModel> users;
  final List<AdminPaymentModel> payments;
  final List<AdminWasherModel> washers;

  /// Returns an empty admin snapshot model.
  factory AdminSnapshotModel.empty() {
    return AdminSnapshotModel(
      stats: AdminDashboardStatsModel.empty(),
      bookings: const <AdminBookingModel>[],
      users: const <AdminUserSummaryModel>[],
      payments: const <AdminPaymentModel>[],
      washers: const <AdminWasherModel>[],
    );
  }

  /// Creates an admin snapshot model from a JSON object.
  factory AdminSnapshotModel.fromJson(Map<String, dynamic> json) {
    return AdminSnapshotModel(
      stats: AdminDashboardStatsModel.fromJson(
        json['stats'] as Map<String, dynamic>? ?? <String, dynamic>{},
      ),
      bookings: (json['bookings'] as List<dynamic>? ?? <dynamic>[]).map((
        dynamic item,
      ) {
        return AdminBookingModel.fromJson(item as Map<String, dynamic>);
      }).toList(),
      users: (json['users'] as List<dynamic>? ?? <dynamic>[]).map((
        dynamic item,
      ) {
        return AdminUserSummaryModel.fromJson(item as Map<String, dynamic>);
      }).toList(),
      payments: (json['payments'] as List<dynamic>? ?? <dynamic>[]).map((
        dynamic item,
      ) {
        return AdminPaymentModel.fromJson(item as Map<String, dynamic>);
      }).toList(),
      washers: (json['washers'] as List<dynamic>? ?? <dynamic>[]).map((
        dynamic item,
      ) {
        return AdminWasherModel.fromJson(item as Map<String, dynamic>);
      }).toList(),
    );
  }

  /// Serializes the admin snapshot model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'stats': stats.toJson(),
      'bookings': bookings
          .map((AdminBookingModel item) => item.toJson())
          .toList(),
      'users': users
          .map((AdminUserSummaryModel item) => item.toJson())
          .toList(),
      'payments': payments
          .map((AdminPaymentModel item) => item.toJson())
          .toList(),
      'washers': washers.map((AdminWasherModel item) => item.toJson()).toList(),
    };
  }

  /// Returns a new model with the provided overrides.
  AdminSnapshotModel copyWith({
    AdminDashboardStatsModel? stats,
    List<AdminBookingModel>? bookings,
    List<AdminUserSummaryModel>? users,
    List<AdminPaymentModel>? payments,
    List<AdminWasherModel>? washers,
  }) {
    return AdminSnapshotModel(
      stats: stats ?? this.stats,
      bookings: bookings ?? this.bookings,
      users: users ?? this.users,
      payments: payments ?? this.payments,
      washers: washers ?? this.washers,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    stats,
    bookings,
    users,
    payments,
    washers,
  ];
}
