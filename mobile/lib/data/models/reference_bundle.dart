import 'announcement.dart';
import 'app_notification.dart';
import 'bus_report.dart';
import 'bus_route.dart';
import 'fare.dart';
import 'json_utils.dart';
import 'schedule.dart';

class ReferenceBundle {
  const ReferenceBundle({
    required this.routes,
    required this.schedules,
    required this.fareRules,
    required this.announcements,
    required this.reports,
    required this.notifications,
    required this.version,
    required this.generatedAt,
    this.lastSyncedAt,
    this.source = 'demo',
  });

  final List<BusRoute> routes;
  final List<Schedule> schedules;
  final List<FareRule> fareRules;
  final List<Announcement> announcements;
  final List<BusReport> reports;
  final List<AppNotification> notifications;
  final String version;
  final DateTime generatedAt;
  final DateTime? lastSyncedAt;
  final String source;

  factory ReferenceBundle.fromJson(Map<String, dynamic> json) {
    return ReferenceBundle(
      routes: asMapList(json['routes'])
          .map(BusRoute.fromJson)
          .toList(growable: false),
      schedules: asMapList(json['schedules'])
          .map(Schedule.fromJson)
          .toList(growable: false),
      fareRules: asMapList(json['fare_rules'])
          .map(FareRule.fromJson)
          .toList(growable: false),
      announcements: asMapList(json['announcements'])
          .map(Announcement.fromJson)
          .toList(growable: false),
      reports: asMapList(json['reports'])
          .map(BusReport.fromJson)
          .toList(growable: false),
      notifications: asMapList(json['notifications'])
          .map(AppNotification.fromJson)
          .toList(growable: false),
      version: asString(json['version'], fallback: '1'),
      generatedAt: asDateTime(json['generated_at']) ?? DateTime.now(),
      lastSyncedAt: asDateTime(json['last_synced_at']),
      source: asString(json['source'], fallback: 'demo'),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'routes': routes.map((route) => route.toJson()).toList(growable: false),
      'schedules': schedules.map((item) => item.toJson()).toList(growable: false),
      'fare_rules': fareRules.map((item) => item.toJson()).toList(growable: false),
      'announcements':
          announcements.map((item) => item.toJson()).toList(growable: false),
      'reports': reports.map((item) => item.toJson()).toList(growable: false),
      'notifications':
          notifications.map((item) => item.toJson()).toList(growable: false),
      'version': version,
      'generated_at': generatedAt.toIso8601String(),
      'last_synced_at': lastSyncedAt?.toIso8601String(),
      'source': source,
    };
  }
}
