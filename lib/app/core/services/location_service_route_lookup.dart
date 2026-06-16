part of 'location_service.dart';

extension LocationServiceRouteLookup on LocationService {
  /// Fetches a drivable route snapshot between two map points.
  Future<RouteSnapshotModel> fetchRoute({
    required latlong.LatLng from,
    required latlong.LatLng to,
  }) async {
    final double fallbackDistance = Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
    if (fallbackDistance < 5) {
      return const RouteSnapshotModel(
        points: <latlong.LatLng>[],
        distanceMeters: 0,
        durationSeconds: 0,
      );
    }
    try {
      final Response<dynamic> response = await _geoClient.get<dynamic>(
        'https://router.project-osrm.org/route/v1/driving/'
        '${from.longitude},${from.latitude};${to.longitude},${to.latitude}',
        queryParameters: <String, dynamic>{
          'overview': 'full',
          'geometries': 'geojson',
        },
      );
      final Map<String, dynamic> data = Map<String, dynamic>.from(
        response.data as Map<dynamic, dynamic>,
      );
      final List<dynamic> routes =
          data['routes'] as List<dynamic>? ?? <dynamic>[];
      if (routes.isEmpty) {
        return _fallbackRoute(from: from, to: to, distanceMeters: fallbackDistance);
      }
      final Map<String, dynamic> route = Map<String, dynamic>.from(
        routes.first as Map<dynamic, dynamic>,
      );
      final Map<String, dynamic> geometry = Map<String, dynamic>.from(
        route['geometry'] as Map<dynamic, dynamic>? ?? <dynamic, dynamic>{},
      );
      final List<dynamic> coordinates =
          geometry['coordinates'] as List<dynamic>? ?? <dynamic>[];
      final List<latlong.LatLng> points = coordinates.map((dynamic item) {
        final List<dynamic> pair = item as List<dynamic>;
        return latlong.LatLng(
          (pair[1] as num).toDouble(),
          (pair[0] as num).toDouble(),
        );
      }).toList(growable: false);
      if (points.isEmpty) {
        return _fallbackRoute(from: from, to: to, distanceMeters: fallbackDistance);
      }
      return RouteSnapshotModel(
        points: points,
        distanceMeters: (route['distance'] as num? ?? fallbackDistance).toDouble(),
        durationSeconds: (route['duration'] as num? ?? 0).toDouble(),
      );
    } catch (error, stackTrace) {
      Helpers.logger.w(
        'Unable to fetch route polyline.',
        error: error,
        stackTrace: stackTrace,
      );
      return _fallbackRoute(from: from, to: to, distanceMeters: fallbackDistance);
    }
  }

  /// Fetches a drivable route polyline between two map points.
  Future<List<latlong.LatLng>> fetchRoutePolyline({
    required latlong.LatLng from,
    required latlong.LatLng to,
  }) async {
    final RouteSnapshotModel route = await fetchRoute(from: from, to: to);
    return route.points;
  }

  RouteSnapshotModel _fallbackRoute({
    required latlong.LatLng from,
    required latlong.LatLng to,
    required double distanceMeters,
  }) {
    final double durationSeconds = distanceMeters == 0 ? 0 : distanceMeters / 8;
    return RouteSnapshotModel(
      points: <latlong.LatLng>[from, to],
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds,
    );
  }
}
