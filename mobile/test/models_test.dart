import 'package:ceresgo_mobile/data/models/bus_report.dart';
import 'package:ceresgo_mobile/data/models/bus_route.dart';
import 'package:ceresgo_mobile/data/models/fare.dart';
import 'package:ceresgo_mobile/data/models/queued_report.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('route JSON from the Laravel resource is parsed in stop order', () {
    final route = BusRoute.fromJson(<String, dynamic>{
      'id': 10,
      'route_code': 'RTE-010',
      'route_name': 'Tagbilaran – Panglao',
      'origin_name': 'Tagbilaran City',
      'destination_name': 'Panglao',
      'estimated_duration_minutes': 45,
      'stops': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 2,
          'stop_name': 'Panglao',
          'municipality': 'Panglao',
          'stop_order': 2,
          'distance_from_origin_km': '20.50',
        },
        <String, dynamic>{
          'id': 1,
          'stop_name': 'Tagbilaran City',
          'municipality': 'Tagbilaran City',
          'stop_order': 1,
          'distance_from_origin_km': '0.00',
        },
      ],
    });

    expect(route.code, 'RTE-010');
    expect(route.stops.map((stop) => stop.name), <String>[
      'Tagbilaran City',
      'Panglao',
    ]);
    expect(route.isValidTrip(1, 2), isTrue);
    expect(route.isValidTrip(2, 1), isFalse);
    expect(route.durationLabel, '45 min');
    expect(route.stopCountLabel, '2 stops');
  });

  test('fare rule JSON can match by published stop names', () {
    final rule = FareRule.fromJson(<String, dynamic>{
      'id': 55,
      'route_id': 10,
      'route_name': 'Tagbilaran – Panglao',
      'origin': 'Tagbilaran City',
      'destination': 'Panglao',
      'category': 'regular',
      'base_fare': '50.00',
      'discount_amount': '0.00',
      'final_fare': '50.00',
      'effective_from': '2026-11-01',
      'effective_until': null,
      'approval_status': 'approved',
    });

    expect(
      rule.matches(
        routeId: 10,
        originStopId: 1,
        destinationStopId: 2,
        category: 'regular',
        onDate: DateTime(2026, 12, 5),
        originName: 'Tagbilaran City',
        destinationName: 'Panglao',
      ),
      isTrue,
    );
    expect(rule.finalFare, 50);
    expect(rule.isApproved, isTrue);
  });

  test('community report freshness windows are applied', () {
    final now = DateTime(2026, 12, 5, 12);
    BusReport report(Duration age) => BusReport(
          id: 'RPT-TEST',
          type: ReportType.sighting,
          location: 'Terminal',
          reportedAt: now.subtract(age),
          receivedAt: now.subtract(age),
        );

    expect(report(const Duration(minutes: 10)).freshnessAt(now), ReportFreshness.fresh);
    expect(report(const Duration(minutes: 60)).freshnessAt(now), ReportFreshness.aging);
    expect(report(const Duration(minutes: 200)).freshnessAt(now), ReportFreshness.stale);
  });

  test('queued report serialization preserves the idempotency id', () {
    final now = DateTime(2026, 12, 5, 12);
    final report = BusReport(
      id: 'local-id',
      type: ReportType.seatAvailability,
      location: 'Tubigon port',
      reportedAt: now,
      receivedAt: now,
      seatAvailability: 'available',
      status: ReportStatus.queued,
      localId: 'local-id',
    );
    final queued = QueuedReport(
      localId: 'local-id',
      report: report,
      queuedAt: now,
    );

    final restored = QueuedReport.fromJson(queued.toJson());

    expect(restored.localId, 'local-id');
    expect(restored.report.type, ReportType.seatAvailability);
    expect(restored.report.seatAvailability, 'available');
    expect(restored.report.status, ReportStatus.queued);
  });
}
