import 'package:equatable/equatable.dart';

class LiveLocationModel extends Equatable {
  const LiveLocationModel({
    required this.latitude,
    required this.longitude,
    required this.label,
    required this.accuracy,
    required this.heading,
    required this.capturedAt,
  });

  final double latitude;
  final double longitude;
  final String label;
  final double accuracy;
  final double heading;
  final DateTime capturedAt;

  /// Creates a live location model from a JSON object.
  factory LiveLocationModel.fromJson(Map<String, dynamic> json) {
    return LiveLocationModel(
      latitude: (json['latitude'] as num? ?? 0).toDouble(),
      longitude: (json['longitude'] as num? ?? 0).toDouble(),
      label: json['label'] as String? ?? '',
      accuracy: (json['accuracy'] as num? ?? 0).toDouble(),
      heading: (json['heading'] as num? ?? 0).toDouble(),
      capturedAt:
          DateTime.tryParse(json['captured_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  /// Serializes the live location model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      'label': label,
      'accuracy': accuracy,
      'heading': heading,
      'captured_at': capturedAt.toIso8601String(),
    };
  }

  /// Returns a new model with the provided overrides.
  LiveLocationModel copyWith({
    double? latitude,
    double? longitude,
    String? label,
    double? accuracy,
    double? heading,
    DateTime? capturedAt,
  }) {
    return LiveLocationModel(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      label: label ?? this.label,
      accuracy: accuracy ?? this.accuracy,
      heading: heading ?? this.heading,
      capturedAt: capturedAt ?? this.capturedAt,
    );
  }

  @override
  List<Object?> get props {
    return <Object?>[latitude, longitude, label, accuracy, heading, capturedAt];
  }
}
