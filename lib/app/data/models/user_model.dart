import 'package:carwash/app/core/utils/helpers.dart';
import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserModel extends Equatable {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.avatarUrl,
    required this.role,
    required this.tier,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String avatarUrl;
  final String role;
  final String tier;
  final DateTime createdAt;

  /// Returns an empty user model.
  factory UserModel.empty() {
    return UserModel(
      id: '',
      name: '',
      email: '',
      phone: '',
      avatarUrl: '',
      role: '',
      tier: '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  /// Returns true when the user has admin access.
  bool get isAdmin => role.trim().toLowerCase() == 'admin';

  /// Creates a user model from a JSON object.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      name:
          json['name'] as String? ??
          json['full_name'] as String? ??
          json['display_name'] as String? ??
          '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? json['phone_number'] as String? ?? '',
      avatarUrl:
          json['avatar_url'] as String? ??
          json['profile_image_url'] as String? ??
          '',
      role: json['role'] as String? ?? '',
      tier: json['tier'] as String? ?? json['membership_tier'] as String? ?? '',
      createdAt:
          Helpers.parseSupabaseDateTime(json['created_at']) ??
          Helpers.pakistanNow(),
    );
  }

  /// Creates a user model from the authenticated Supabase user.
  factory UserModel.fromSupabase(User user) {
    final Map<String, dynamic> metadata =
        user.userMetadata ?? <String, dynamic>{};
    return UserModel(
      id: user.id,
      name:
          metadata['full_name'] as String? ??
          metadata['name'] as String? ??
          (user.email ?? '').split('@').first,
      email: user.email ?? '',
      phone: user.phone ?? metadata['phone'] as String? ?? '',
      avatarUrl: metadata['avatar_url'] as String? ?? '',
      role: metadata['role'] as String? ?? '',
      tier: metadata['tier'] as String? ?? '',
      createdAt:
          Helpers.parseSupabaseDateTime(user.createdAt) ??
          Helpers.pakistanNow(),
    );
  }

  /// Serializes the user model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar_url': avatarUrl,
      'role': role,
      'tier': tier,
      'created_at': Helpers.toSupabaseIsoString(createdAt),
    };
  }

  /// Serializes editable profile fields for profile updates.
  Map<String, dynamic> toProfileUpdateJson() {
    return <String, dynamic>{
      'name': name,
      'phone': phone,
      'avatar_url': avatarUrl,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  /// Returns a new model with the provided overrides.
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
    String? role,
    String? tier,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      tier: tier ?? this.tier,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    email,
    phone,
    avatarUrl,
    role,
    tier,
    createdAt,
  ];
}
