part of 'location_service.dart';

extension LocationServiceLookup on LocationService {
  /// Searches an address and returns structured location details.
  Future<AddressLookupModel?> searchAddressLookup(String query) async {
    final String trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      return null;
    }
    try {
      final Response<dynamic> response = await _geoClient.get<dynamic>(
        'https://nominatim.openstreetmap.org/search',
        queryParameters: <String, dynamic>{
          'q': trimmedQuery,
          'format': 'jsonv2',
          'limit': 1,
          'addressdetails': 1,
          'accept-language': 'en',
        },
      );
      final List<dynamic> rows = response.data as List<dynamic>;
      if (rows.isEmpty) {
        return null;
      }
      return _lookupFromRow(
        Map<String, dynamic>.from(rows.first as Map<dynamic, dynamic>),
        fallbackLabel: trimmedQuery,
      );
    } catch (error, stackTrace) {
      Helpers.logger.w(
        'Unable to search location.',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Reverse geocodes coordinates into structured location details.
  Future<AddressLookupModel?> reverseGeocodeLookup({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final Response<dynamic> response = await _geoClient.get<dynamic>(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: <String, dynamic>{
          'format': 'jsonv2',
          'lat': latitude,
          'lon': longitude,
          'zoom': 18,
          'addressdetails': 1,
          'accept-language': 'en',
        },
      );
      return _lookupFromRow(
        Map<String, dynamic>.from(response.data as Map<dynamic, dynamic>),
      );
    } catch (error, stackTrace) {
      Helpers.logger.w(
        'Unable to reverse geocode location.',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  AddressLookupModel _lookupFromRow(
    Map<String, dynamic> row, {
    String fallbackLabel = '',
  }) {
    final Map<String, dynamic> address = row['address'] is Map
        ? Map<String, dynamic>.from(row['address'] as Map<dynamic, dynamic>)
        : <String, dynamic>{};
    final String displayName = (row['display_name'] as String? ?? fallbackLabel)
        .trim();
    final String fullAddress = _fullAddress(
      address,
      displayName,
      fallbackLabel,
    );
    return AddressLookupModel(
      fullAddress: fullAddress,
      addressLine: _addressLine(address, fullAddress, fallbackLabel),
      city: _city(address),
      state: (address['state'] as String? ?? '').trim(),
      postalCode: (address['postcode'] as String? ?? '').trim(),
      latitude: double.parse(row['lat'].toString()),
      longitude: double.parse(row['lon'].toString()),
    );
  }

  String _fullAddress(
    Map<String, dynamic> address,
    String displayName,
    String fallbackLabel,
  ) {
    final List<String> parts = _cleanAddressParts(<String>[
      _addressLine(address, displayName, fallbackLabel),
      _city(address),
      (address['state'] as String? ?? '').trim(),
      (address['postcode'] as String? ?? '').trim(),
      (address['country'] as String? ?? '').trim(),
    ]);
    if (parts.isNotEmpty) {
      return parts.join(', ');
    }
    final List<String> displayParts = _cleanAddressParts(
      displayName.split(','),
    );
    if (displayParts.isNotEmpty) {
      return displayParts.join(', ');
    }
    return fallbackLabel;
  }

  String _addressLine(
    Map<String, dynamic> address,
    String fullAddress,
    String fallbackLabel,
  ) {
    final String houseNumber = (address['house_number'] as String? ?? '')
        .trim();
    final String road = (address['road'] as String? ?? '').trim();
    final List<String> lineParts = _cleanAddressParts(<String>[
      houseNumber,
      road,
    ]);
    final String line = lineParts.join(' ').trim();
    if (line.isNotEmpty) {
      return line;
    }
    for (final String key in <String>['neighbourhood', 'suburb', 'quarter']) {
      final List<String> values = _cleanAddressParts(<String>[
        (address[key] as String? ?? '').trim(),
      ]);
      final String value = values.isEmpty ? '' : values.first;
      if (value.isNotEmpty) {
        return value;
      }
    }
    if (fullAddress.isNotEmpty) {
      return fullAddress.split(',').first.trim();
    }
    return fallbackLabel;
  }

  String _city(Map<String, dynamic> address) {
    for (final String key in <String>['city', 'town', 'village', 'county']) {
      final List<String> values = _cleanAddressParts(<String>[
        (address[key] as String? ?? '').trim(),
      ]);
      final String value = values.isEmpty ? '' : values.first;
      if (value.isNotEmpty) {
        return value;
      }
    }
    return '';
  }

  List<String> _cleanAddressParts(Iterable<String> parts) {
    final RegExp latinPattern = RegExp(r'[A-Za-z0-9]');
    final List<String> cleaned = <String>[];
    for (final String part in parts) {
      final String trimmed = part.trim();
      if (trimmed.isEmpty || !latinPattern.hasMatch(trimmed)) {
        continue;
      }
      if (cleaned.contains(trimmed)) {
        continue;
      }
      cleaned.add(trimmed);
    }
    return cleaned;
  }
}
