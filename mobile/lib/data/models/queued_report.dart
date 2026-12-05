import 'bus_report.dart';
import 'json_utils.dart';

/// A report created on the device that has not yet been accepted by the API.
///
/// The local UUID is the idempotency key recommended by the documentation:
/// retrying the same queued report must not create a duplicate server record.
class QueuedReport {
  const QueuedReport({
    required this.localId,
    required this.report,
    required this.queuedAt,
    this.attempts = 0,
    this.lastError,
  });

  final String localId;
  final BusReport report;
  final DateTime queuedAt;
  final int attempts;
  final String? lastError;

  factory QueuedReport.fromJson(Map<String, dynamic> json) {
    return QueuedReport(
      localId: asString(json['local_id']),
      report: BusReport.fromJson(asMap(json['report'])),
      queuedAt: asDateTime(json['queued_at']) ?? DateTime.now(),
      attempts: asInt(json['attempts']),
      lastError: asNullableString(json['last_error']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'local_id': localId,
      'report': report.toJson(),
      'queued_at': queuedAt.toIso8601String(),
      'attempts': attempts,
      'last_error': lastError,
    };
  }

  QueuedReport copyWith({
    BusReport? report,
    int? attempts,
    String? lastError,
  }) {
    return QueuedReport(
      localId: localId,
      report: report ?? this.report,
      queuedAt: queuedAt,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
    );
  }
}
