import 'package:equatable/equatable.dart';

class AdminDashboardStatsModel extends Equatable {
  const AdminDashboardStatsModel({
    required this.totalBookings,
    required this.pendingBookings,
    required this.confirmedBookings,
    required this.cancelledBookings,
    required this.todaysBookings,
    required this.totalRevenue,
  });

  final int totalBookings;
  final int pendingBookings;
  final int confirmedBookings;
  final int cancelledBookings;
  final int todaysBookings;
  final double totalRevenue;

  /// Returns an empty dashboard stats model.
  factory AdminDashboardStatsModel.empty() {
    return const AdminDashboardStatsModel(
      totalBookings: 0,
      pendingBookings: 0,
      confirmedBookings: 0,
      cancelledBookings: 0,
      todaysBookings: 0,
      totalRevenue: 0,
    );
  }

  /// Creates dashboard stats from a JSON object.
  factory AdminDashboardStatsModel.fromJson(Map<String, dynamic> json) {
    return AdminDashboardStatsModel(
      totalBookings: json['total_bookings'] as int? ?? 0,
      pendingBookings: json['pending_bookings'] as int? ?? 0,
      confirmedBookings: json['confirmed_bookings'] as int? ?? 0,
      cancelledBookings: json['cancelled_bookings'] as int? ?? 0,
      todaysBookings: json['todays_bookings'] as int? ?? 0,
      totalRevenue: (json['total_revenue'] as num? ?? 0).toDouble(),
    );
  }

  /// Serializes dashboard stats to JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'total_bookings': totalBookings,
      'pending_bookings': pendingBookings,
      'confirmed_bookings': confirmedBookings,
      'cancelled_bookings': cancelledBookings,
      'todays_bookings': todaysBookings,
      'total_revenue': totalRevenue,
    };
  }

  /// Returns a new model with the provided overrides.
  AdminDashboardStatsModel copyWith({
    int? totalBookings,
    int? pendingBookings,
    int? confirmedBookings,
    int? cancelledBookings,
    int? todaysBookings,
    double? totalRevenue,
  }) {
    return AdminDashboardStatsModel(
      totalBookings: totalBookings ?? this.totalBookings,
      pendingBookings: pendingBookings ?? this.pendingBookings,
      confirmedBookings: confirmedBookings ?? this.confirmedBookings,
      cancelledBookings: cancelledBookings ?? this.cancelledBookings,
      todaysBookings: todaysBookings ?? this.todaysBookings,
      totalRevenue: totalRevenue ?? this.totalRevenue,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    totalBookings,
    pendingBookings,
    confirmedBookings,
    cancelledBookings,
    todaysBookings,
    totalRevenue,
  ];
}
