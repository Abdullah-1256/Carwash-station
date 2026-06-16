part of 'location_service.dart';

extension LocationServiceStationLookup on LocationService {
  /// Fetches nearby service stations around a map point within the radius.
  Future<List<ServiceStationModel>> fetchNearbyServiceStations({
    required double latitude,
    required double longitude,
    int radiusMeters = 3000,
  }) async {
    try {
      final String query =
          '''
[out:json][timeout:15];
(
  node["amenity"="car_wash"](around:$radiusMeters,$latitude,$longitude);
  way["amenity"="car_wash"](around:$radiusMeters,$latitude,$longitude);
  node["shop"="car_repair"](around:$radiusMeters,$latitude,$longitude);
  way["shop"="car_repair"](around:$radiusMeters,$latitude,$longitude);
  node["amenity"="fuel"](around:$radiusMeters,$latitude,$longitude);
  way["amenity"="fuel"](around:$radiusMeters,$latitude,$longitude);
);
out center tags;
''';
      final Response<dynamic> response = await _geoClient.get<dynamic>(
        'https://overpass-api.de/api/interpreter',
        queryParameters: <String, dynamic>{'data': query},
      );
      final Map<String, dynamic> data = Map<String, dynamic>.from(
        response.data as Map<dynamic, dynamic>,
      );
      final List<dynamic> elements =
          data['elements'] as List<dynamic>? ?? <dynamic>[];
      final List<ServiceStationModel> stations =
          elements
              .map(
                (dynamic element) => _stationFromElement(
                  Map<String, dynamic>.from(element as Map<dynamic, dynamic>),
                  latitude: latitude,
                  longitude: longitude,
                ),
              )
              .whereType<ServiceStationModel>()
              .toList()
            ..sort(
              (ServiceStationModel first, ServiceStationModel second) =>
                  first.distanceMeters.compareTo(second.distanceMeters),
            );
      return _dedupeStations(stations);
    } catch (error, stackTrace) {
      Helpers.logger.w(
        'Unable to fetch nearby service stations.',
        error: error,
        stackTrace: stackTrace,
      );
      return <ServiceStationModel>[];
    }
  }

  ServiceStationModel? _stationFromElement(
    Map<String, dynamic> element, {
    required double latitude,
    required double longitude,
  }) {
    final Map<String, dynamic> tags = element['tags'] is Map
        ? Map<String, dynamic>.from(element['tags'] as Map<dynamic, dynamic>)
        : <String, dynamic>{};
    final double? stationLatitude = _coordinate(
      element['lat'],
      (element['center'] as Map<dynamic, dynamic>?)?['lat'],
    );
    final double? stationLongitude = _coordinate(
      element['lon'],
      (element['center'] as Map<dynamic, dynamic>?)?['lon'],
    );
    if (stationLatitude == null || stationLongitude == null) {
      return null;
    }
    final String name = _stationName(tags);
    final String address = _stationAddress(tags);
    final double distance = Geolocator.distanceBetween(
      latitude,
      longitude,
      stationLatitude,
      stationLongitude,
    );
    return ServiceStationModel(
      id: '${element['type'] ?? 'node'}-${element['id'] ?? name}',
      name: name,
      address: address,
      latitude: stationLatitude,
      longitude: stationLongitude,
      distanceMeters: distance,
      category: _stationCategory(tags),
    );
  }

  double? _coordinate(Object? primary, Object? fallback) {
    final Object? value = primary ?? fallback;
    if (value == null) {
      return null;
    }
    return (value as num).toDouble();
  }

  String _stationName(Map<String, dynamic> tags) {
    final String name = _englishText(
      (tags['name:en'] as String? ?? tags['name'] as String? ?? '').trim(),
    );
    if (name.isNotEmpty) {
      return name;
    }
    final String category = _stationCategory(tags);
    if (category == 'fuel') {
      return 'Fuel station';
    }
    if (category == 'repair') {
      return 'Car repair station';
    }
    return 'Car wash station';
  }

  String _stationAddress(Map<String, dynamic> tags) {
    final List<String> parts = <String>[
      (tags['addr:housenumber'] as String? ?? '').trim(),
      (tags['addr:street'] as String? ?? '').trim(),
      (tags['addr:city'] as String? ?? '').trim(),
    ].map(_englishText).where((String value) => value.isNotEmpty).toList();
    return parts.join(', ');
  }

  String _stationCategory(Map<String, dynamic> tags) {
    if ((tags['amenity'] as String? ?? '') == 'fuel') {
      return 'fuel';
    }
    if ((tags['shop'] as String? ?? '') == 'car_repair' ||
        (tags['amenity'] as String? ?? '') == 'car_repair') {
      return 'repair';
    }
    return 'car_wash';
  }

  List<ServiceStationModel> _dedupeStations(
    List<ServiceStationModel> stations,
  ) {
    final Set<String> seen = <String>{};
    final List<ServiceStationModel> unique = <ServiceStationModel>[];
    for (final ServiceStationModel station in stations) {
      final String key =
          '${station.name.toLowerCase()}-${station.latitude.toStringAsFixed(5)}-${station.longitude.toStringAsFixed(5)}';
      if (seen.add(key)) {
        unique.add(station);
      }
    }
    return unique;
  }

  String _englishText(String value) {
    final RegExp latinPattern = RegExp(r'[A-Za-z0-9]');
    return latinPattern.hasMatch(value) ? value : '';
  }
}
