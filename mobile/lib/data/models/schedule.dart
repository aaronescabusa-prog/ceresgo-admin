import 'json_utils.dart';

class Schedule {
  const Schedule({
    required this.id,
    required this.routeId,
    required this.routeName,
    required this.departureTime,
    required this.operatingDays,
    this.status = 'active',
    this.effectiveFrom,
    this.effectiveUntil,
    this.updatedAt,
  });

  final int id;
  final int routeId;
  final String routeName;
  final String departureTime;
  final List<String> operatingDays;
  final String status;
  final DateTime? effectiveFrom;
  final DateTime? effectiveUntil;
  final DateTime? updatedAt;

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: asInt(json['id']),
      routeId: asInt(json['route_id'] ?? json['routeId']),
      routeName: asString(
        json['route_name'] ?? json['route'] ?? json['name'],
        fallback: 'Unnamed route',
      ),
      departureTime: asString(
        json['departure_time'] ?? json['departure'],
        fallback: '--:--',
      ),
      operatingDays: asStringList(
        json['operating_days'] ?? json['service_days'] ?? json['operatingDays'],
      ),
      status: asString(
        json['schedule_status'] ?? json['status'],
        fallback: 'active',
      ),
      effectiveFrom: asDateTime(
        json['effective_from'] ?? json['effectiveFrom'],
      ),
      effectiveUntil: asDateTime(
        json['effective_until'] ?? json['effectiveUntil'],
      ),
      updatedAt: asDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'route_id': routeId,
      'route_name': routeName,
      'departure_time': departureTime,
      'operating_days': operatingDays,
      'schedule_status': status,
      'effective_from': effectiveFrom?.toIso8601String(),
      'effective_until': effectiveUntil?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  bool get isActive => status.toLowerCase() == 'active';

  Schedule copyWith({
    int? id,
    int? routeId,
    String? routeName,
    String? departureTime,
    List<String>? operatingDays,
    String? status,
    DateTime? effectiveFrom,
    DateTime? effectiveUntil,
    DateTime? updatedAt,
  }) {
    return Schedule(
      id: id ?? this.id,
      routeId: routeId ?? this.routeId,
      routeName: routeName ?? this.routeName,
      departureTime: departureTime ?? this.departureTime,
      operatingDays: operatingDays ?? this.operatingDays,
      status: status ?? this.status,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      effectiveUntil: effectiveUntil ?? this.effectiveUntil,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
