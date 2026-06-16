import 'package:carwash/app/core/utils/helpers.dart';
import 'package:equatable/equatable.dart';

class AdminUserSummaryModel extends Equatable {
  const AdminUserSummaryModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.avatarUrl,
    required this.totalBookings,
    this.joinedAt,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String avatarUrl;
  final int totalBookings;
  final DateTime? joinedAt;

  /// Creates an admin user summary model from a JSON object.
  factory AdminUserSummaryModel.fromJson(Map<String, dynamic> json) {
    return AdminUserSummaryModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      role: json['role'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String? ?? '',
      totalBookings: json['total_bookings'] as int? ?? 0,
      joinedAt: Helpers.parseSupabaseDateTime(json['joined_at']),
    );
  }

  /// Serializes the admin user summary model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'avatar_url': avatarUrl,
      'total_bookings': totalBookings,
      'joined_at': Helpers.toSupabaseIsoString(joinedAt),
    };
  }

  /// Returns a new model with the provided overrides.
  AdminUserSummaryModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? avatarUrl,
    int? totalBookings,
    DateTime? joinedAt,
  }) {
    return AdminUserSummaryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      totalBookings: totalBookings ?? this.totalBookings,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    email,
    phone,
    role,
    avatarUrl,
    totalBookings,
    joinedAt,
  ];
}
