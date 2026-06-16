import 'package:equatable/equatable.dart';

class AdminWasherModel extends Equatable {
  const AdminWasherModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.status,
  });

  final String id;
  final String name;
  final String phone;
  final String status;

  /// Returns true when the washer is available for work.
  bool get isAvailable => status.trim().toLowerCase() == 'available';

  /// Creates an admin washer model from a JSON object.
  factory AdminWasherModel.fromJson(Map<String, dynamic> json) {
    return AdminWasherModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      status: json['status'] as String? ?? '',
    );
  }

  /// Serializes the admin washer model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'phone': phone,
      'status': status,
    };
  }

  /// Returns a new model with the provided overrides.
  AdminWasherModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? status,
  }) {
    return AdminWasherModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => <Object?>[id, name, phone, status];
}
