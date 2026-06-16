import 'package:carwash/app/data/models/service_station_model.dart';

class ServiceStationBookingArguments {
  /// Builds route arguments for opening booking from a service station.
  static Map<String, String> fromStation(ServiceStationModel station) {
    final List<String> parts = <String>[
      station.address,
      station.distanceLabel,
    ].where((String value) => value.trim().isNotEmpty).toList();
    return <String, String>{
      'location_id': 'station-${station.id}',
      'location_title': station.name,
      'location_subtitle': parts.join(' • '),
      'location_kind': 'garage',
      'latitude': station.latitude.toString(),
      'longitude': station.longitude.toString(),
    };
  }
}
