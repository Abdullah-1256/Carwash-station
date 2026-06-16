import 'package:equatable/equatable.dart';

class LocationModel extends Equatable {
  const LocationModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.kind,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String title;
  final String subtitle;
  final bool isSelected;
  final String kind;
  final double? latitude;
  final double? longitude;

  /// Creates a location model from a JSON object.
  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      isSelected: json['is_selected'] as bool? ?? false,
      kind: json['kind'] as String? ?? 'delivery',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  /// Serializes the location model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'is_selected': isSelected,
      'kind': kind,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  /// Returns a new model with the provided overrides.
  LocationModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    bool? isSelected,
    String? kind,
    double? latitude,
    double? longitude,
  }) {
    return LocationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      isSelected: isSelected ?? this.isSelected,
      kind: kind ?? this.kind,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  @override
  List<Object?> get props {
    return <Object?>[
      id,
      title,
      subtitle,
      isSelected,
      kind,
      latitude,
      longitude,
    ];
  }
}
