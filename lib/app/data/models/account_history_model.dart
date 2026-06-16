import 'package:carwash/app/core/utils/helpers.dart';
import 'package:equatable/equatable.dart';

class AccountHistoryModel extends Equatable {
  const AccountHistoryModel({
    required this.id,
    required this.eventType,
    required this.title,
    required this.description,
    this.createdAt,
  });

  final String id;
  final String eventType;
  final String title;
  final String description;
  final DateTime? createdAt;

  /// Creates an account history model from a JSON object.
  factory AccountHistoryModel.fromJson(Map<String, dynamic> json) {
    return AccountHistoryModel(
      id: json['id'] as String? ?? '',
      eventType: json['event_type'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      createdAt: Helpers.parseSupabaseDateTime(json['created_at']),
    );
  }

  /// Serializes the account history model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'event_type': eventType,
      'title': title,
      'description': description,
      'created_at': Helpers.toSupabaseIsoString(createdAt),
    };
  }

  /// Returns a new model with the provided overrides.
  AccountHistoryModel copyWith({
    String? id,
    String? eventType,
    String? title,
    String? description,
    DateTime? createdAt,
  }) {
    return AccountHistoryModel(
      id: id ?? this.id,
      eventType: eventType ?? this.eventType,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props {
    return <Object?>[id, eventType, title, description, createdAt];
  }
}
