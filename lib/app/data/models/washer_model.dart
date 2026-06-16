import 'package:equatable/equatable.dart';

class WasherModel extends Equatable {
  const WasherModel({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.rating,
    required this.badges,
    required this.colorSeed,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String subtitle;
  final double rating;
  final List<String> badges;
  final String colorSeed;
  final double latitude;
  final double longitude;

  /// Creates a washer model from a JSON object.
  factory WasherModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawBadges =
        json['badges'] as List<dynamic>? ?? <dynamic>[];
    return WasherModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      rating: (json['rating'] as num? ?? 0).toDouble(),
      badges: rawBadges.map((dynamic item) => item.toString()).toList(),
      colorSeed: json['color_seed'] as String? ?? 'green',
      latitude: (json['latitude'] as num? ?? 0).toDouble(),
      longitude: (json['longitude'] as num? ?? 0).toDouble(),
    );
  }

  /// Serializes the washer model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'subtitle': subtitle,
      'rating': rating,
      'badges': badges,
      'color_seed': colorSeed,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  /// Returns a new model with the provided overrides.
  WasherModel copyWith({
    String? id,
    String? name,
    String? subtitle,
    double? rating,
    List<String>? badges,
    String? colorSeed,
    double? latitude,
    double? longitude,
  }) {
    return WasherModel(
      id: id ?? this.id,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      rating: rating ?? this.rating,
      badges: badges ?? this.badges,
      colorSeed: colorSeed ?? this.colorSeed,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    subtitle,
    rating,
    badges,
    colorSeed,
    latitude,
    longitude,
  ];
}
