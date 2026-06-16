import 'package:equatable/equatable.dart';

class PackageModel extends Equatable {
  const PackageModel({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.features,
    required this.isFeatured,
  });

  final String id;
  final String name;
  final double price;
  final String description;
  final List<String> features;
  final bool isFeatured;

  /// Creates a package model from a JSON object.
  factory PackageModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawFeatures =
        json['features'] as List<dynamic>? ?? <dynamic>[];
    return PackageModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      price: (json['price'] as num? ?? 0).toDouble(),
      description: json['description'] as String? ?? '',
      features: rawFeatures.map((dynamic item) => item.toString()).toList(),
      isFeatured: json['is_featured'] as bool? ?? false,
    );
  }

  /// Serializes the package model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'price': price,
      'description': description,
      'features': features,
      'is_featured': isFeatured,
    };
  }

  /// Returns a new model with the provided overrides.
  PackageModel copyWith({
    String? id,
    String? name,
    double? price,
    String? description,
    List<String>? features,
    bool? isFeatured,
  }) {
    return PackageModel(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      description: description ?? this.description,
      features: features ?? this.features,
      isFeatured: isFeatured ?? this.isFeatured,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    price,
    description,
    features,
    isFeatured,
  ];
}
