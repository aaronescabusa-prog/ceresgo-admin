import '../../core/utils/formatters.dart';
import 'json_utils.dart';

enum ReportType {
  sighting,
  seatAvailability;

  String get label {
    switch (this) {
      case ReportType.sighting:
        return 'Bus sighting';
      case ReportType.seatAvailability:
        return 'Seat availability';
    }
  }

  String get wireValue {
    switch (this) {
      case ReportType.sighting:
        return 'sighting';
      case ReportType.seatAvailability:
        return 'seat_availability';
    }
  }

  static ReportType fromWire(String? value) {
    switch ((value ?? '').toLowerCase()) {
      case 'seat_availability':
      case 'seat':
      case 'seats':
        return ReportType.seatAvailability;
      default:
        return ReportType.sighting;
    }
  }
}

enum ReportSource {
  community,
  official;

  String get label {
    switch (this) {
      case ReportSource.community:
        return 'Community report';
      case ReportSource.official:
        return 'Official GPS · simulated';
    }
  }

  static ReportSource fromWire(String? value) {
    return (value ?? '').toLowerCase() == 'official'
        ? ReportSource.official
        : ReportSource.community;
  }
}

enum ReportStatus {
  visible,
  pending,
  stale,
  hidden,
  queued;

  String get label {
    switch (this) {
      case ReportStatus.visible:
        return 'Visible';
      case ReportStatus.pending:
        return 'Pending review';
      case ReportStatus.stale:
        return 'Stale';
      case ReportStatus.hidden:
        return 'Hidden';
      case ReportStatus.queued:
        return 'Queued locally';
    }
  }

  static ReportStatus fromWire(String? value) {
    switch ((value ?? '').toLowerCase()) {
      case 'pending':
      case 'pending_review':
        return ReportStatus.pending;
      case 'stale':
        return ReportStatus.stale;
      case 'hidden':
        return ReportStatus.hidden;
      case 'queued':
        return ReportStatus.queued;
      default:
        return ReportStatus.visible;
    }
  }
}

enum ReportFreshness {
  fresh,
  aging,
  stale;

  String get label {
    switch (this) {
      case ReportFreshness.fresh:
        return 'Fresh';
      case ReportFreshness.aging:
        return 'Aging';
      case ReportFreshness.stale:
        return 'May be stale';
    }
  }
}

class BusReport {
  const BusReport({
    required this.id,
    required this.type,
    required this.location,
    required this.reportedAt,
    required this.receivedAt,
    this.routeId,
    this.routeName,
    this.busNumber,
    this.latitude,
    this.longitude,
    this.seatAvailability,
    this.notes,
    this.source = ReportSource.community,
    this.status = ReportStatus.visible,
    this.submittedBy,
    this.localId,
  });

  final String id;
  final ReportType type;
  final int? routeId;
  final String? routeName;
  final String? busNumber;
  final String location;
  final double? latitude;
  final double? longitude;
  final String? seatAvailability;
  final String? notes;
  final DateTime reportedAt;
  final DateTime receivedAt;
  final ReportSource source;
  final ReportStatus status;
  final String? submittedBy;
  final String? localId;

  bool get isOfficial => source == ReportSource.official;

  bool get isQueued => status == ReportStatus.queued;

  bool get isVisible =>
      status == ReportStatus.visible || status == ReportStatus.stale;

  String get title {
    if (routeName != null && routeName!.trim().isNotEmpty) {
      return routeName!;
    }
    if (busNumber != null && busNumber!.trim().isNotEmpty) {
      return 'Bus ${busNumber!}';
    }
    return type.label;
  }

  String get seatLabel => friendlySeatAvailability(seatAvailability);

  ReportFreshness freshnessAt(DateTime now) {
    final age = ageInMinutes(reportedAt, now: now);
    if (status == ReportStatus.stale || age > 120) {
      return ReportFreshness.stale;
    }
    if (age > 45) {
      return ReportFreshness.aging;
    }
    return ReportFreshness.fresh;
  }

  factory BusReport.fromJson(Map<String, dynamic> json) {
    final reportedAt = asDateTime(
      json['reported_at'] ?? json['created_at'],
    ) ??
        DateTime.now();
    return BusReport(
      id: asString(json['id'], fallback: 'report-${reportedAt.millisecondsSinceEpoch}'),
      type: ReportType.fromWire(json['type'] ?? json['report_type']),
      routeId: asNullableInt(json['route_id']),
      routeName: asNullableString(json['route_name'] ?? json['route']),
      busNumber: asNullableString(json['bus_number'] ?? json['bus']),
      location: asString(
        json['location'] ?? json['location_landmark'],
        fallback: 'Location not provided',
      ),
      latitude: asNullableDouble(json['latitude']),
      longitude: asNullableDouble(json['longitude']),
      seatAvailability: asNullableString(
        json['seat_availability'] ?? json['availability_status'],
      ),
      notes: asNullableString(json['notes']),
      reportedAt: reportedAt,
      receivedAt: asDateTime(json['received_at']) ?? reportedAt,
      source: ReportSource.fromWire(json['source_type'] ?? json['source']),
      status: ReportStatus.fromWire(json['status']),
      submittedBy: asNullableString(json['submitted_by']),
      localId: asNullableString(json['local_id']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type.wireValue,
      'route_id': routeId,
      'route_name': routeName,
      'bus_number': busNumber,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'seat_availability': seatAvailability,
      'notes': notes,
      'reported_at': reportedAt.toIso8601String(),
      'received_at': receivedAt.toIso8601String(),
      'source_type': source == ReportSource.official ? 'official' : 'community',
      'status': status.name,
      'submitted_by': submittedBy,
      'local_id': localId,
    };
  }

  BusReport copyWith({
    String? id,
    ReportType? type,
    int? routeId,
    String? routeName,
    String? busNumber,
    String? location,
    double? latitude,
    double? longitude,
    String? seatAvailability,
    String? notes,
    DateTime? reportedAt,
    DateTime? receivedAt,
    ReportSource? source,
    ReportStatus? status,
    String? submittedBy,
    String? localId,
  }) {
    return BusReport(
      id: id ?? this.id,
      type: type ?? this.type,
      routeId: routeId ?? this.routeId,
      routeName: routeName ?? this.routeName,
      busNumber: busNumber ?? this.busNumber,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      seatAvailability: seatAvailability ?? this.seatAvailability,
      notes: notes ?? this.notes,
      reportedAt: reportedAt ?? this.reportedAt,
      receivedAt: receivedAt ?? this.receivedAt,
      source: source ?? this.source,
      status: status ?? this.status,
      submittedBy: submittedBy ?? this.submittedBy,
      localId: localId ?? this.localId,
    );
  }
}
