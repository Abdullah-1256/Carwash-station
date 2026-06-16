import 'package:carwash/app/core/utils/helpers.dart';
import 'package:equatable/equatable.dart';

class SavedAddressModel extends Equatable {
  const SavedAddressModel({
    required this.id,
    required this.userId,
    required this.label,
    required this.addressLine,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.isDefault,
    this.latitude,
    this.longitude,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String label;
  final String addressLine;
  final String city;
  final String state;
  final String postalCode;
  final bool isDefault;
  final double? latitude;
  final double? longitude;
  final DateTime? createdAt;

  /// Creates a saved address model from a JSON object.
  factory SavedAddressModel.fromJson(Map<String, dynamic> json) {
    return SavedAddressModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      addressLine: json['address_line'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      postalCode: json['postal_code'] as String? ?? '',
      isDefault: json['is_default'] as bool? ?? false,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      createdAt: Helpers.parseSupabaseDateTime(json['created_at']),
    );
  }

  /// Serializes the saved address model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'user_id': userId,
      'label': label,
      'address_line': addressLine,
      'city': city,
      'state': state,
      'postal_code': postalCode,
      'is_default': isDefault,
      'latitude': latitude,
      'longitude': longitude,
      'created_at': Helpers.toSupabaseIsoString(createdAt),
    };
  }

  /// Serializes the saved address for creation.
  Map<String, dynamic> toCreateJson() {
    final Map<String, dynamic> data = toJson();
    if (id.trim().isEmpty) {
      data.remove('id');
    }
    data['created_at'] =
        Helpers.toSupabaseIsoString(createdAt ?? DateTime.now()) ?? '';
    return data;
  }

  /// Serializes editable address fields for updates.
  Map<String, dynamic> toUpdateJson() {
    return <String, dynamic>{
      'label': label,
      'address_line': addressLine,
      'city': city,
      'state': state,
      'postal_code': postalCode,
      'is_default': isDefault,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  /// Returns a new model with the provided overrides.
  SavedAddressModel copyWith({
    String? id,
    String? userId,
    String? label,
    String? addressLine,
    String? city,
    String? state,
    String? postalCode,
    bool? isDefault,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
  }) {
    return SavedAddressModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      label: label ?? this.label,
      addressLine: addressLine ?? this.addressLine,
      city: city ?? this.city,
      state: state ?? this.state,
      postalCode: postalCode ?? this.postalCode,
      isDefault: isDefault ?? this.isDefault,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    userId,
    label,
    addressLine,
    city,
    state,
    postalCode,
    isDefault,
    latitude,
    longitude,
    createdAt,
  ];
}
