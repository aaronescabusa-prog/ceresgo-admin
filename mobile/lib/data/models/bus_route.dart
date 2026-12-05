import '../../core/utils/formatters.dart';
import 'json_utils.dart';

class RouteStop {
  const RouteStop({
    required this.stopId,
    required this.name,
    required this.order,
    this.municipality,
    this.latitude,
    this.longitude,
    this.distanceFromOriginKm,
  });

  final int stopId;
  final String name;
  final int order;
  final String? municipality;
  final double? latitude;
  final double? longitude;
  final double? distanceFromOriginKm;

  factory RouteStop.fromJson(Map<String, dynamic> json, {int fallbackOrder = 1}) {
    return RouteStop(
      stopId: asInt(json['stop_id'] ?? json['id']),
      name: asString(json['stop_name'] ?? json['name'], fallback: 'Unnamed stop'),
      order: asInt(json['stop_order'] ?? json['order'], fallback: fallbackOrder),
      municipality: asNullableString(json['municipality']),
      latitude: asNullableDouble(json['latitude']),
      longitude: asNullableDouble(json['longitude']),
      distanceFromOriginKm: asNullableDouble(
        json['distance_from_origin_km'] ?? json['distance_from_origin'],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'stop_id': stopId,
      'stop_name': name,
      'stop_order': order,
      'municipality': municipality,
      'latitude': latitude,
      'longitude': longitude,
      'distance_from_origin_km': distanceFromOriginKm,
    };
  }
}

class BusRoute {
  const BusRoute({
    required this.id,
    required this.code,
    required this.name,
    required this.originName,
    required this.destinationName,
    required this.stops,
    this.durationMinutes,
    this.status = 'active',
    this.updatedAt,
  });

  final int id;
  final String code;
  final String name;
  final String originName;
  final String destinationName;
  final int? durationMinutes;
  final String status;
  final List<RouteStop> stops;
  final DateTime? updatedAt;

  factory BusRoute.fromJson(Map<String, dynamic> json) {
    final rawStops = asMapList(json['stops']);
    final stops = <RouteStop>[];
    for (var index = 0; index < rawStops.length; index++) {
      stops.add(RouteStop.fromJson(rawStops[index], fallbackOrder: index + 1));
    }
    stops.sort((a, b) => a.order.compareTo(b.order));
    return BusRoute(
      id: asInt(json['id']),
      code: asString(json['route_code'] ?? json['code']),
      name: asString(
        json['route_name'] ?? json['name'],
        fallback: 'Unnamed route',
      ),
      originName: asString(
        json['origin_name'] ?? json['origin'],
        fallback: stops.isNotEmpty ? stops.first.name : 'Unknown origin',
      ),
      destinationName: asString(
        json['destination_name'] ?? json['destination'],
        fallback: stops.isNotEmpty ? stops.last.name : 'Unknown destination',
      ),
      durationMinutes: asNullableInt(
        json['estimated_duration_minutes'] ?? json['duration_minutes'],
      ),
      status: asString(json['route_status'] ?? json['status'], fallback: 'active'),
      updatedAt: asDateTime(json['updated_at'] ?? json['last_updated_at']),
      stops: List<RouteStop>.unmodifiable(stops),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'route_code': code,
      'route_name': name,
      'origin_name': originName,
      'destination_name': destinationName,
      'estimated_duration_minutes': durationMinutes,
      'route_status': status,
      'updated_at': updatedAt?.toIso8601String(),
      'stops': stops.map((stop) => stop.toJson()).toList(growable: false),
    };
  }

  String get durationLabel => formatDurationMinutes(durationMinutes);

  String get stopCountLabel => pluralize(stops.length, 'stop');

  RouteStop? stopById(int stopId) {
    for (final stop in stops) {
      if (stop.stopId == stopId) {
        return stop;
      }
    }
    return null;
  }

  int? indexOfStop(int stopId) {
    for (var index = 0; index < stops.length; index++) {
      if (stops[index].stopId == stopId) {
        return index;
      }
    }
    return null;
  }

  bool containsStop(int stopId) => indexOfStop(stopId) != null;

  bool isValidTrip(int originStopId, int destinationStopId) {
    final originIndex = indexOfStop(originStopId);
    final destinationIndex = indexOfStop(destinationStopId);
    if (originIndex == null || destinationIndex == null) {
      return false;
    }
    return originIndex < destinationIndex;
  }

  String get stopSummary {
    if (stops.isEmpty) {
      return 'Stop sequence not published';
    }
    if (stops.length <= 4) {
      return stops.map((stop) => stop.name).join(' · ');
    }
    return '${stops.first.name} · ${stops[1].name} · … · ${stops.last.name}';
  }

  BusRoute copyWith({
    int? id,
    String? code,
    String? name,
    String? originName,
    String? destinationName,
    int? durationMinutes,
    String? status,
    List<RouteStop>? stops,
    DateTime? updatedAt,
  }) {
    return BusRoute(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      originName: originName ?? this.originName,
      destinationName: destinationName ?? this.destinationName,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      status: status ?? this.status,
      stops: stops ?? this.stops,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
