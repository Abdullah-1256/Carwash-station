import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart' as latlong;

class RouteSnapshotModel extends Equatable {
  const RouteSnapshotModel({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
  });

  final List<latlong.LatLng> points;
  final double distanceMeters;
  final double durationSeconds;

  /// Creates a route snapshot model from a JSON object.
  factory RouteSnapshotModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawPoints = json['points'] as List<dynamic>? ?? <dynamic>[];
    return RouteSnapshotModel(
      points: rawPoints.map((dynamic item) {
        final Map<String, dynamic> point = Map<String, dynamic>.from(
          item as Map<dynamic, dynamic>,
        );
        return latlong.LatLng(
          (point['latitude'] as num? ?? 0).toDouble(),
          (point['longitude'] as num? ?? 0).toDouble(),
        );
      }).toList(growable: false),
      distanceMeters: (json['distance_meters'] as num? ?? 0).toDouble(),
      durationSeconds: (json['duration_seconds'] as num? ?? 0).toDouble(),
    );
  }

  /// Serializes the route snapshot model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'points': points.map((latlong.LatLng point) {
        return <String, double>{
          'latitude': point.latitude,
          'longitude': point.longitude,
        };
      }).toList(growable: false),
      'distance_meters': distanceMeters,
      'duration_seconds': durationSeconds,
    };
  }

  /// Returns a new model with the provided overrides.
  RouteSnapshotModel copyWith({
    List<latlong.LatLng>? points,
    double? distanceMeters,
    double? durationSeconds,
  }) {
    return RouteSnapshotModel(
      points: points ?? this.points,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      durationSeconds: durationSeconds ?? this.durationSeconds,
    );
  }

  @override
  List<Object?> get props => <Object?>[points, distanceMeters, durationSeconds];
}
