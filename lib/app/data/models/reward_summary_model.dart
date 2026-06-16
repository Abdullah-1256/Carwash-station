import 'package:carwash/app/core/utils/helpers.dart';
import 'package:equatable/equatable.dart';
import 'package:carwash/app/core/utils/booking_schedule_parser.dart';

class RewardSummaryModel extends Equatable {
  const RewardSummaryModel({
    required this.notificationCount,
    required this.rewardPoints,
    required this.pointsToNextTier,
    required this.completedBookings,
    required this.upcomingCount,
    required this.totalSpent,
    required this.nextSchedule,
    required this.nextAddress,
  });

  final int notificationCount;
  final int rewardPoints;
  final int pointsToNextTier;
  final int completedBookings;
  final int upcomingCount;
  final double totalSpent;
  final String nextSchedule;
  final String nextAddress;

  /// Creates an empty rewards summary.
  factory RewardSummaryModel.empty() {
    return const RewardSummaryModel(
      notificationCount: 0,
      rewardPoints: 0,
      pointsToNextTier: 3000,
      completedBookings: 0,
      upcomingCount: 0,
      totalSpent: 0,
      nextSchedule: '',
      nextAddress: '',
    );
  }

  /// Creates a rewards summary model from a JSON object.
  factory RewardSummaryModel.fromJson(Map<String, dynamic> json) {
    final DateTime? nextScheduledAt = _readDateTime(json['next_scheduled_at']);
    final String nextSchedule = (json['next_schedule'] as String? ?? '').trim();
    return RewardSummaryModel(
      notificationCount: json['notification_count'] as int? ?? 0,
      rewardPoints: json['reward_points'] as int? ?? 0,
      pointsToNextTier: json['points_to_next_tier'] as int? ?? 3000,
      completedBookings: json['completed_bookings'] as int? ?? 0,
      upcomingCount: json['upcoming_count'] as int? ?? 0,
      totalSpent: (json['total_spent'] as num? ?? 0).toDouble(),
      nextSchedule: nextScheduledAt == null
          ? nextSchedule
          : BookingScheduleParser.formatLabel(nextScheduledAt),
      nextAddress: json['next_address'] as String? ?? '',
    );
  }

  /// Serializes the rewards summary model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'notification_count': notificationCount,
      'reward_points': rewardPoints,
      'points_to_next_tier': pointsToNextTier,
      'completed_bookings': completedBookings,
      'upcoming_count': upcomingCount,
      'total_spent': totalSpent,
      'next_schedule': nextSchedule,
      'next_address': nextAddress,
    };
  }

  /// Returns a new model with the provided overrides.
  RewardSummaryModel copyWith({
    int? notificationCount,
    int? rewardPoints,
    int? pointsToNextTier,
    int? completedBookings,
    int? upcomingCount,
    double? totalSpent,
    String? nextSchedule,
    String? nextAddress,
  }) {
    return RewardSummaryModel(
      notificationCount: notificationCount ?? this.notificationCount,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      pointsToNextTier: pointsToNextTier ?? this.pointsToNextTier,
      completedBookings: completedBookings ?? this.completedBookings,
      upcomingCount: upcomingCount ?? this.upcomingCount,
      totalSpent: totalSpent ?? this.totalSpent,
      nextSchedule: nextSchedule ?? this.nextSchedule,
      nextAddress: nextAddress ?? this.nextAddress,
    );
  }

  @override
  List<Object?> get props {
    return <Object?>[
      notificationCount,
      rewardPoints,
      pointsToNextTier,
      completedBookings,
      upcomingCount,
      totalSpent,
      nextSchedule,
      nextAddress,
    ];
  }

  static DateTime? _readDateTime(Object? value) {
    return Helpers.parseSupabaseDateTime(value);
  }
}
