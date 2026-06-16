import 'package:equatable/equatable.dart';

class AddressLookupModel extends Equatable {
  const AddressLookupModel({
    required this.fullAddress,
    required this.addressLine,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.latitude,
    required this.longitude,
  });

  final String fullAddress;
  final String addressLine;
  final String city;
  final String state;
  final String postalCode;
  final double latitude;
  final double longitude;

  /// Returns a short label for address lists and chips.
  String get label {
    final String firstPart = addressLine.trim();
    if (firstPart.isNotEmpty) {
      return firstPart;
    }
    return fullAddress.split(',').first.trim();
  }

  /// Returns a new model with the provided overrides.
  AddressLookupModel copyWith({
    String? fullAddress,
    String? addressLine,
    String? city,
    String? state,
    String? postalCode,
    double? latitude,
    double? longitude,
  }) {
    return AddressLookupModel(
      fullAddress: fullAddress ?? this.fullAddress,
      addressLine: addressLine ?? this.addressLine,
      city: city ?? this.city,
      state: state ?? this.state,
      postalCode: postalCode ?? this.postalCode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    fullAddress,
    addressLine,
    city,
    state,
    postalCode,
    latitude,
    longitude,
  ];
}
