import '../../core/security/password_hasher.dart';
import '../models/announcement.dart';
import '../models/app_notification.dart';
import '../models/bus_report.dart';
import '../models/bus_route.dart';
import '../models/fare.dart';
import '../models/reference_bundle.dart';
import '../models/schedule.dart';
import '../models/user_account.dart';

/// Bundled demonstration dataset.
///
/// Every record is illustrative. Names, fares, schedules, and report content
/// must be replaced or validated with authorized sources before operational use.
class DemoData {
  const DemoData._();

  static const String demoEmail = 'maria.delacruz@example.test';
  static const String demoPassword = 'ceresgo123';

  static DateTime _monthsAgo(DateTime now, int months) {
    var year = now.year;
    var month = now.month - months;
    while (month <= 0) {
      month += 12;
      year -= 1;
    }
    return DateTime(year, month, 1);
  }

  static List<RouteStop> _stops(
    List<(int, String, String, double)> values,
  ) {
    return List<RouteStop>.generate(values.length, (index) {
      final value = values[index];
      return RouteStop(
        stopId: value.$1,
        name: value.$2,
        municipality: value.$3,
        order: index + 1,
        distanceFromOriginKm: value.$4,
      );
    });
  }

  static List<BusRoute> routes(DateTime now) {
    final updatedAt = now.subtract(const Duration(hours: 6));
    return <BusRoute>[
      BusRoute(
        id: 1,
        code: 'RTE-001',
        name: 'Tagbilaran \u2013 Carmen',
        originName: 'Tagbilaran City',
        destinationName: 'Carmen',
        durationMinutes: 85,
        updatedAt: updatedAt,
        stops: _stops(const <(int, String, String, double)>[
          (1, 'Tagbilaran City', 'Tagbilaran City', 0),
          (2, 'Corella', 'Corella', 8),
          (3, 'Sikatuna', 'Sikatuna', 18),
          (4, 'Carmen', 'Carmen', 42),
        ]),
      ),
      BusRoute(
        id: 2,
        code: 'RTE-002',
        name: 'Tagbilaran \u2013 Tubigon',
        originName: 'Tagbilaran City',
        destinationName: 'Tubigon',
        durationMinutes: 100,
        updatedAt: updatedAt,
        stops: _stops(const <(int, String, String, double)>[
          (1, 'Tagbilaran City', 'Tagbilaran City', 0),
          (5, 'Maribojoc', 'Maribojoc', 14),
          (6, 'Loon', 'Loon', 30),
          (7, 'Tubigon', 'Tubigon', 52),
        ]),
      ),
      BusRoute(
        id: 3,
        code: 'RTE-003',
        name: 'Tagbilaran \u2013 Jagna',
        originName: 'Tagbilaran City',
        destinationName: 'Jagna',
        durationMinutes: 125,
        updatedAt: updatedAt,
        stops: _stops(const <(int, String, String, double)>[
          (1, 'Tagbilaran City', 'Tagbilaran City', 0),
          (8, 'Albuquerque', 'Albuquerque', 12),
          (9, 'Loay', 'Loay', 26),
          (10, 'Garcia Hernandez', 'Garcia Hernandez', 45),
          (11, 'Jagna', 'Jagna', 63),
        ]),
      ),
      BusRoute(
        id: 4,
        code: 'RTE-004',
        name: 'Tagbilaran \u2013 Ubay',
        originName: 'Tagbilaran City',
        destinationName: 'Ubay',
        durationMinutes: 190,
        updatedAt: updatedAt,
        stops: _stops(const <(int, String, String, double)>[
          (1, 'Tagbilaran City', 'Tagbilaran City', 0),
          (12, 'Bilar', 'Bilar', 35),
          (4, 'Carmen', 'Carmen', 42),
          (13, 'Trinidad', 'Trinidad', 75),
          (14, 'Ubay', 'Ubay', 108),
        ]),
      ),
      BusRoute(
        id: 5,
        code: 'RTE-005',
        name: 'Tagbilaran \u2013 Anda',
        originName: 'Tagbilaran City',
        destinationName: 'Anda',
        durationMinutes: 170,
        updatedAt: updatedAt,
        stops: _stops(const <(int, String, String, double)>[
          (1, 'Tagbilaran City', 'Tagbilaran City', 0),
          (15, 'Dimiao', 'Dimiao', 35),
          (16, 'Valencia', 'Valencia', 70),
          (17, 'Anda', 'Anda', 98),
        ]),
      ),
    ];
  }

  static List<Schedule> schedules(DateTime now) {
    final effectiveFrom = _monthsAgo(now, 1);
    final updatedAt = now.subtract(const Duration(days: 2));
    Schedule schedule(
      int id,
      int routeId,
      String routeName,
      String departure,
      List<String> days,
    ) {
      return Schedule(
        id: id,
        routeId: routeId,
        routeName: routeName,
        departureTime: departure,
        operatingDays: days,
        effectiveFrom: effectiveFrom,
        updatedAt: updatedAt,
      );
    }

    const daily = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const monWedFri = <String>['Mon', 'Wed', 'Fri'];
    const tueThuSat = <String>['Tue', 'Thu', 'Sat'];
    return <Schedule>[
      schedule(1, 1, 'Tagbilaran \u2013 Carmen', '05:30', daily),
      schedule(2, 1, 'Tagbilaran \u2013 Carmen', '08:00', daily),
      schedule(3, 1, 'Tagbilaran \u2013 Carmen', '12:30', daily),
      schedule(4, 2, 'Tagbilaran \u2013 Tubigon', '06:00', daily),
      schedule(5, 2, 'Tagbilaran \u2013 Tubigon', '09:15', daily),
      schedule(6, 2, 'Tagbilaran \u2013 Tubigon', '14:00', monWedFri),
      schedule(7, 3, 'Tagbilaran \u2013 Jagna', '05:45', daily),
      schedule(8, 3, 'Tagbilaran \u2013 Jagna', '10:00', daily),
      schedule(9, 4, 'Tagbilaran \u2013 Ubay', '05:30', tueThuSat),
      schedule(10, 4, 'Tagbilaran \u2013 Ubay', '13:00', tueThuSat),
      schedule(11, 5, 'Tagbilaran \u2013 Anda', '06:30', monWedFri),
      schedule(12, 5, 'Tagbilaran \u2013 Anda', '11:30', monWedFri),
    ];
  }

  static List<FareRule> fareRules(DateTime now) {
    final routes = DemoData.routes(now);
    final effectiveFrom = _monthsAgo(now, 1);
    final effectiveUntil = DateTime(now.year + 1, now.month, now.day);
    final totals = <int, double>{1: 82, 2: 74, 3: 98, 4: 120, 5: 110};
    var nextId = 1001;
    final rules = <FareRule>[];
    for (final route in routes) {
      final total = totals[route.id] ?? 80;
      final lastDistance =
          route.stops.last.distanceFromOriginKm ?? (route.stops.length * 10.0);
      for (var originIndex = 0;
          originIndex < route.stops.length - 1;
          originIndex++) {
        final origin = route.stops[originIndex];
        for (var destinationIndex = originIndex + 1;
            destinationIndex < route.stops.length;
            destinationIndex++) {
          final destination = route.stops[destinationIndex];
          final originDistance = origin.distanceFromOriginKm ?? 0;
          final destinationDistance =
              destination.distanceFromOriginKm ?? lastDistance;
          final distance = (destinationDistance - originDistance).clamp(
            1,
            lastDistance,
          );
          final base = (total * (distance / lastDistance)).roundToDouble();
          final baseFare = base < 10 ? 10.0 : base;
          for (final category in FareCategory.all) {
            final discount = category.code == 'regular'
                ? 0.0
                : (baseFare * 0.2).roundToDouble();
            rules.add(
              FareRule(
                id: nextId++,
                routeId: route.id,
                routeName: route.name,
                originStopId: origin.stopId,
                destinationStopId: destination.stopId,
                originName: origin.name,
                destinationName: destination.name,
                category: category.code,
                baseFare: baseFare,
                discountAmount: discount,
                finalFare: baseFare - discount,
                effectiveFrom: effectiveFrom,
                effectiveUntil: effectiveUntil,
                approvalStatus: 'approved',
                sourceReference:
                    'DEMO-MATRIX-${route.code}-${now.year}-${now.month.toString().padLeft(2, '0')}',
                updatedAt: now.subtract(const Duration(days: 3)),
              ),
            );
          }
        }
      }
    }
    return rules;
  }

  static List<Announcement> announcements(DateTime now) {
    return <Announcement>[
      Announcement(
        id: 1,
        title: 'Welcome to the CeresGo Bohol demo',
        body:
            'This build previews the passenger experience described in system '
            'documentation v1.2. Routes, schedules, fares, and reports are '
            'demonstration data and must be validated with authorized sources '
            'before operational use.',
        audience: 'All users',
        publishedAt: now.subtract(const Duration(days: 6)),
        expiresAt: now.add(const Duration(days: 60)),
      ),
      Announcement(
        id: 2,
        title: 'Sample schedule update: Tagbilaran \u2013 Tubigon',
        body:
            'A demonstration departure was added at 2:00 PM on Mondays, '
            'Wednesdays, and Fridays. Confirm actual departure times with the '
            'bus operator.',
        audience: 'All users',
        publishedAt: now.subtract(const Duration(days: 3)),
        expiresAt: now.add(const Duration(days: 30)),
      ),
      Announcement(
        id: 3,
        title: 'Fare estimates require an approved rule',
        body:
            'CeresGo only displays a fare when an approved, effective-dated '
            'fare rule matches the selected route, stops, and passenger '
            'category. If no rule matches, confirm the fare with the operator.',
        audience: 'All users',
        publishedAt: now.subtract(const Duration(days: 2)),
        expiresAt: now.add(const Duration(days: 90)),
      ),
      Announcement(
        id: 4,
        title: 'How community reports work',
        body:
            'Sightings and seat reports are passenger-submitted observations. '
            'They are separate from official GPS data, may be delayed or '
            'inaccurate, and can be hidden or expired by moderators.',
        audience: 'All users',
        publishedAt: now.subtract(const Duration(days: 1)),
        expiresAt: now.add(const Duration(days: 45)),
      ),
    ];
  }

  static List<BusReport> reports(DateTime now) {
    BusReport report({
      required String id,
      required ReportType type,
      required int routeId,
      required String routeName,
      required String busNumber,
      required String location,
      required Duration age,
      required ReportSource source,
      required ReportStatus status,
      String? seatAvailability,
      String? notes,
    }) {
      final reportedAt = now.subtract(age);
      return BusReport(
        id: id,
        type: type,
        routeId: routeId,
        routeName: routeName,
        busNumber: busNumber,
        location: location,
        seatAvailability: seatAvailability,
        notes: notes,
        reportedAt: reportedAt,
        receivedAt: reportedAt.add(const Duration(minutes: 1)),
        source: source,
        status: status,
      );
    }

    return <BusReport>[
      report(
        id: 'RPT-1001',
        type: ReportType.sighting,
        routeId: 1,
        routeName: 'Tagbilaran \u2013 Carmen',
        busNumber: 'BUS-024',
        location: 'Tagbilaran City terminal',
        age: const Duration(minutes: 12),
        source: ReportSource.community,
        status: ReportStatus.visible,
        notes: 'Boarding passengers at the terminal.',
      ),
      report(
        id: 'RPT-1002',
        type: ReportType.seatAvailability,
        routeId: 2,
        routeName: 'Tagbilaran \u2013 Tubigon',
        busNumber: 'BUS-031',
        location: 'Tubigon port terminal',
        age: const Duration(minutes: 38),
        source: ReportSource.community,
        status: ReportStatus.visible,
        seatAvailability: 'available',
        notes: 'Several seats still available when the bus arrived.',
      ),
      report(
        id: 'RPT-1003',
        type: ReportType.sighting,
        routeId: 3,
        routeName: 'Tagbilaran \u2013 Jagna',
        busNumber: 'BUS-036',
        location: 'Loay junction',
        age: const Duration(minutes: 75),
        source: ReportSource.community,
        status: ReportStatus.visible,
        notes: 'Heading east toward Jagna.',
      ),
      report(
        id: 'RPT-1004',
        type: ReportType.seatAvailability,
        routeId: 1,
        routeName: 'Tagbilaran \u2013 Carmen',
        busNumber: 'BUS-018',
        location: 'Corella town center',
        age: const Duration(minutes: 140),
        source: ReportSource.community,
        status: ReportStatus.stale,
        seatAvailability: 'limited',
        notes: 'Older report; seats may have changed.',
      ),
      report(
        id: 'RPT-1005',
        type: ReportType.sighting,
        routeId: 4,
        routeName: 'Tagbilaran \u2013 Ubay',
        busNumber: 'BUS-027',
        location: 'Trinidad public market',
        age: const Duration(minutes: 25),
        source: ReportSource.community,
        status: ReportStatus.pending,
        notes: 'Awaiting moderator review.',
      ),
      report(
        id: 'RPT-1006',
        type: ReportType.sighting,
        routeId: 2,
        routeName: 'Tagbilaran \u2013 Tubigon',
        busNumber: 'BUS-031',
        location: 'Loon coastal road',
        age: const Duration(minutes: 4),
        source: ReportSource.official,
        status: ReportStatus.visible,
        notes:
            'Simulated official GPS feed for interface demonstration; not live '
            'fleet data.',
      ),
    ];
  }

  static List<AppNotification> notifications(DateTime now) {
    return <AppNotification>[
      AppNotification(
        id: 1,
        title: 'Welcome to CeresGo Bohol',
        message:
            'Browse sample routes, schedules, fare estimates, and community '
            'reports. Demonstration data only.',
        category: 'General',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: 2,
        title: 'Sample schedule update',
        message:
            'Tagbilaran \u2013 Tubigon now includes a 2:00 PM demonstration '
            'departure on selected days.',
        category: 'Schedule',
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
      AppNotification(
        id: 3,
        title: 'Community report guidance',
        message:
            'Community reports are separate from official GPS data and may '
            'expire. Always check the report time.',
        category: 'Reports',
        createdAt: now.subtract(const Duration(days: 2)),
        readAt: now.subtract(const Duration(days: 1)),
      ),
      AppNotification(
        id: 4,
        title: 'Fare data validation',
        message:
            'Fares are shown only when an approved, effective-dated rule '
            'matches your trip.',
        category: 'Fares',
        createdAt: now.subtract(const Duration(days: 3)),
        readAt: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  static ReferenceBundle bundle({DateTime? now}) {
    final reference = now ?? DateTime.now();
    return ReferenceBundle(
      routes: routes(reference),
      schedules: schedules(reference),
      fareRules: fareRules(reference),
      announcements: announcements(reference),
      reports: reports(reference),
      notifications: notifications(reference),
      version: 'demo-${reference.year}${reference.month.toString().padLeft(2, '0')}',
      generatedAt: reference,
      source: 'demo',
    );
  }

  static List<DemoAccount> accounts() {
    final user = UserAccount(
      id: 'local-user-1',
      name: 'Maria Dela Cruz',
      email: demoEmail,
      phone: '+63 917 555 0148',
      passengerCategory: 'regular',
      role: 'user',
      createdAt: DateTime(2026, 10, 21),
    );
    return <DemoAccount>[
      DemoAccount(
        user: user,
        passwordHash: PasswordHasher.hash(demoEmail, demoPassword),
      ),
    ];
  }
}
