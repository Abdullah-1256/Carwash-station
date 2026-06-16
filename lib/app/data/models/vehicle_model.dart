import 'package:equatable/equatable.dart';

class VehicleModel extends Equatable {
  const VehicleModel({
    required this.id,
    required this.name,
    required this.plate,
    required this.color,
    required this.iconKey,
    required this.isPrimary,
  });

  final String id;
  final String name;
  final String plate;
  final String color;
  final String iconKey;
  final bool isPrimary;

  /// Creates a vehicle model from a JSON object.
  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      plate: json['plate'] as String? ?? '',
      color: json['color'] as String? ?? '',
      iconKey: json['icon_key'] as String? ?? 'sedan',
      isPrimary: json['is_primary'] as bool? ?? false,
    );
  }

  /// Serializes the vehicle model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'plate': plate,
      'color': color,
      'icon_key': iconKey,
      'is_primary': isPrimary,
    };
  }

  /// Serializes the vehicle for Supabase insertion.
  Map<String, dynamic> toCreateJson() {
    final Map<String, dynamic> data = toJson();
    if (id.trim().isEmpty) {
      data.remove('id');
    }
    return data;
  }

  /// Returns a new model with the provided overrides.
  VehicleModel copyWith({
    String? id,
    String? name,
    String? plate,
    String? color,
    String? iconKey,
    bool? isPrimary,
  }) {
    return VehicleModel(
      id: id ?? this.id,
      name: name ?? this.name,
      plate: plate ?? this.plate,
      color: color ?? this.color,
      iconKey: iconKey ?? this.iconKey,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    plate,
    color,
    iconKey,
    isPrimary,
  ];
}
