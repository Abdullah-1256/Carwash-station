import 'package:equatable/equatable.dart';

class ServiceModel extends Equatable {
  const ServiceModel({
    required this.id,
    required this.name,
    required this.price,
    required this.iconKey,
    required this.description,
  });

  final String id;
  final String name;
  final double price;
  final String iconKey;
  final String description;

  /// Creates a service model from a JSON object.
  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      price: (json['price'] as num? ?? 0).toDouble(),
      iconKey: json['icon_key'] as String? ?? 'wash',
      description: json['description'] as String? ?? '',
    );
  }

  /// Serializes the service model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'price': price,
      'icon_key': iconKey,
      'description': description,
    };
  }

  /// Returns a new model with the provided overrides.
  ServiceModel copyWith({
    String? id,
    String? name,
    double? price,
    String? iconKey,
    String? description,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      iconKey: iconKey ?? this.iconKey,
      description: description ?? this.description,
    );
  }

  @override
  List<Object?> get props => <Object?>[id, name, price, iconKey, description];
}
