import 'package:equatable/equatable.dart';

class ServiceStationModel extends Equatable {
  const ServiceStationModel({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.distanceMeters,
    required this.category,
  });

  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double distanceMeters;
  final String category;

  /// Returns a short badge label for station list items.
  String get distanceLabel {
    if (distanceMeters >= 1000) {
      return '${(distanceMeters / 1000).toStringAsFixed(1)} km';
    }
    return '${distanceMeters.round()} m';
  }

  /// Returns a friendly station category label for the UI.
  String get categoryLabel {
    if (category == 'fuel') {
      return 'Fuel';
    }
    if (category == 'repair') {
      return 'Repair';
    }
    return 'Car wash';
  }

  /// Returns a new station model with the provided overrides.
  ServiceStationModel copyWith({
    String? id,
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    double? distanceMeters,
    String? category,
  }) {
    return ServiceStationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      category: category ?? this.category,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    address,
    latitude,
    longitude,
    distanceMeters,
    category,
  ];
}
