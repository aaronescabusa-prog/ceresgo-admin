import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/config/app_config.dart';
import '../core/network/api_exception.dart';
import '../core/network/ceresgo_api.dart';
import '../core/security/password_hasher.dart';
import '../core/storage/local_store.dart';
import '../core/utils/ids.dart';
import '../data/demo/demo_data.dart';
import '../data/models/announcement.dart';
import '../data/models/app_notification.dart';
import '../data/models/bus_report.dart';
import '../data/models/bus_route.dart';
import '../data/models/fare.dart';
import '../data/models/queued_report.dart';
import '../data/models/reference_bundle.dart';
import '../data/models/schedule.dart';
import '../data/models/user_account.dart';
import '../data/services/fare_estimator.dart';

class AppState extends ChangeNotifier {
  AppState(
    this._store, {
    CeresGoApi? api,
    FareEstimator fareEstimator = const FareEstimator(),
  })  : _api = api ?? CeresGoApi(baseUrl: AppConfig.apiBaseUrl),
        // ignore: prefer_initializing_formals
        _fareEstimator = fareEstimator;

  final LocalStore _store;
  final CeresGoApi _api;
  final FareEstimator _fareEstimator;

  bool _initialized = false;
  bool _refreshing = false;
  bool _usingLiveApi = false;
  String? _syncError;
  DateTime? _lastSyncedAt;
  DateTime _dataGeneratedAt = DateTime.now();
  String _dataSource = 'demo';
  String _dataVersion = 'demo';

  List<BusRoute> _routes = <BusRoute>[];
  List<Schedule> _schedules = <Schedule>[];
  List<FareRule> _fareRules = <FareRule>[];
  List<Announcement> _announcements = <Announcement>[];
  List<BusReport> _reports = <BusReport>[];
  List<AppNotification> _notifications = <AppNotification>[];
  List<QueuedReport> _queuedReports = <QueuedReport>[];
  List<DemoAccount> _accounts = <DemoAccount>[];
  final Set<int> _favoriteRouteIds = <int>{};
  final Set<int> _readNotificationIds = <int>{};
  UserAccount? _currentUser;

  bool get isInitialized => _initialized;
  bool get isRefreshing => _refreshing;
  bool get isUsingLiveApi => _usingLiveApi;
  bool get isSignedIn => _currentUser != null;
  String? get syncError => _syncError;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  String get dataVersion => _dataVersion;
  String get dataSource => _dataSource;
  UserAccount? get currentUser => _currentUser;
  List<QueuedReport> get queuedReports =>
      List<QueuedReport>.unmodifiable(_queuedReports);
  int get queuedReportCount => _queuedReports.length;

  String get dataSourceLabel {
    if (_usingLiveApi) {
      return 'Live API · routes and fares';
    }
    if (_dataSource == 'api') {
      return 'Cached API data';
    }
    return 'Demo data';
  }

  List<BusRoute> get routes => List<BusRoute>.unmodifiable(_routes);

  List<Schedule> get schedules => List<Schedule>.unmodifiable(_schedules);

  List<FareRule> get fareRules => List<FareRule>.unmodifiable(_fareRules);

  List<Announcement> get announcements {
    final visible = _announcements
        .where((announcement) => announcement.isVisibleOn(DateTime.now()))
        .toList()
      ..sort((a, b) {
        final aDate = a.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    return List<Announcement>.unmodifiable(visible);
  }

  List<BusReport> get reports {
    final combined = <BusReport>[
      ..._reports,
      ..._queuedReports.map((queued) => queued.report),
    ]..sort((a, b) => b.reportedAt.compareTo(a.reportedAt));
    return List<BusReport>.unmodifiable(combined);
  }

  List<BusReport> get publishedReports => List<BusReport>.unmodifiable(
        _reports.where((report) => report.isVisible).toList()
          ..sort((a, b) => b.reportedAt.compareTo(a.reportedAt)),
      );

  List<AppNotification> get notifications {
    final sorted = List<AppNotification>.of(_notifications)
      ..sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    return List<AppNotification>.unmodifiable(sorted);
  }

  int get unreadNotificationCount {
    return _notifications.where((notification) {
      return !_isNotificationRead(notification);
    }).length;
  }

  Set<int> get favoriteRouteIds => Set<int>.unmodifiable(_favoriteRouteIds);

  List<BusRoute> get favoriteRoutes {
    final favorites = _routes
        .where((route) => _favoriteRouteIds.contains(route.id))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return List<BusRoute>.unmodifiable(favorites);
  }

  List<String> get stopNames {
    final seen = <String>{};
    final names = <String>[];
    for (final route in _routes) {
      for (final stop in route.stops) {
        if (seen.add(stop.name)) {
          names.add(stop.name);
        }
      }
    }
    names.sort();
    return List<String>.unmodifiable(names);
  }

  BusRoute? routeById(int routeId) {
    for (final route in _routes) {
      if (route.id == routeId) {
        return route;
      }
    }
    return null;
  }

  List<Schedule> schedulesForRoute(int routeId) {
    final matches = _schedules
        .where((schedule) => schedule.routeId == routeId && schedule.isActive)
        .toList()
      ..sort((a, b) => a.departureTime.compareTo(b.departureTime));
    return List<Schedule>.unmodifiable(matches);
  }

  List<BusReport> reportsForRoute(int routeId) {
    return List<BusReport>.unmodifiable(
      reports.where((report) => report.routeId == routeId).toList(),
    );
  }

  bool isNotificationRead(AppNotification notification) {
    return _isNotificationRead(notification);
  }

  bool _isNotificationRead(AppNotification notification) {
    return notification.readAt != null ||
        _readNotificationIds.contains(notification.id);
  }

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    _loadAccounts();
    _loadSession();
    _loadFavorites();
    _loadQueuedReports();
    _loadReadNotifications();

    final cached = _store.getJson(StorageKeys.referenceBundle);
    if (cached != null) {
      try {
        _applyBundle(ReferenceBundle.fromJson(cached));
      } on Object {
        _seedDemoData();
      }
    }
    if (_routes.isEmpty) {
      _seedDemoData();
    }
    if (_dataSource == 'demo' &&
        DateTime.now().difference(_dataGeneratedAt).inHours >= 12) {
      _seedDemoData();
    }

    _initialized = true;
    notifyListeners();
    await refresh(silent: true);
  }

  Future<void> refresh({bool silent = false}) async {
    if (_refreshing) {
      return;
    }
    _refreshing = true;
    if (!silent) {
      notifyListeners();
    }
    try {
      if (AppConfig.useLiveApi) {
        final routes = await _api.fetchRoutes();
        final rules = await _api.fetchFareRules();
        if (routes.isEmpty || rules.isEmpty) {
          throw ApiException(
            'The API has no published routes or fare rules yet. Showing the '
            'bundled demonstration data.',
          );
        }
        _routes = routes;
        _fareRules = rules;
        _schedules = _remapSchedules(routes);
        _reports = _remapReports(routes);
        _dataSource = 'api';
        _dataGeneratedAt = DateTime.now();
        _usingLiveApi = true;
        _syncError = null;
        await _syncQueuedReports();
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 350));
        _applyBundle(DemoData.bundle());
        _usingLiveApi = false;
        _syncError = null;
      }
      _lastSyncedAt = DateTime.now();
      _dataVersion = '${_dataSource == 'api' ? 'api' : 'demo'}-'
          '${_lastSyncedAt!.year}'
          '${_lastSyncedAt!.month.toString().padLeft(2, '0')}'
          '${_lastSyncedAt!.day.toString().padLeft(2, '0')}';
      await _persistBundle();
    } on Object catch (error) {
      _usingLiveApi = false;
      _syncError = error is ApiException
          ? error.message
          : 'Could not refresh reference data. Showing cached information.';
      if (_routes.isEmpty) {
        _seedDemoData();
      }
    } finally {
      _refreshing = false;
      notifyListeners();
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    DemoAccount? match;
    for (final account in _accounts) {
      if (account.user.email.toLowerCase() == normalized) {
        match = account;
        break;
      }
    }
    if (match == null) {
      return 'No local demonstration account matches that email.';
    }
    if (!PasswordHasher.verify(normalized, password, match.passwordHash)) {
      return 'Incorrect password. Check the demonstration credentials below.';
    }
    _currentUser = match.user;
    _loadFavorites();
    await _store.setJson(StorageKeys.session, match.user.toJson());
    notifyListeners();
    return null;
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String passengerCategory = 'regular',
  }) async {
    final normalized = email.trim().toLowerCase();
    for (final account in _accounts) {
      if (account.user.email.toLowerCase() == normalized) {
        return 'An account already exists for that email.';
      }
    }
    final user = UserAccount(
      id: 'local-user-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: normalized,
      phone: phone?.trim().isEmpty == true ? null : phone?.trim(),
      passengerCategory: passengerCategory,
      role: 'user',
      createdAt: DateTime.now(),
    );
    final account = DemoAccount(
      user: user,
      passwordHash: PasswordHasher.hash(normalized, password),
    );
    _accounts = <DemoAccount>[..._accounts, account];
    _currentUser = user;
    _favoriteRouteIds.clear();
    _queuedReports = <QueuedReport>[];
    _readNotificationIds.clear();
    await _persistAccounts();
    await _store.setJson(StorageKeys.session, user.toJson());
    await _persistFavorites();
    await _persistQueuedReports();
    await _persistReadNotifications();
    notifyListeners();
    return null;
  }

  Future<void> updateProfile({
    String? name,
    String? phone,
    String? passengerCategory,
  }) async {
    final user = _currentUser;
    if (user == null) {
      return;
    }
    final updated = user.copyWith(
      name: name?.trim().isEmpty == true ? null : name?.trim(),
      phone: phone?.trim().isEmpty == true ? null : phone?.trim(),
      passengerCategory: passengerCategory,
    );
    _currentUser = updated;
    _accounts = _accounts.map((account) {
      if (account.user.id == updated.id) {
        return DemoAccount(
          user: updated,
          passwordHash: account.passwordHash,
        );
      }
      return account;
    }).toList();
    await _persistAccounts();
    await _store.setJson(StorageKeys.session, updated.toJson());
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    _favoriteRouteIds.clear();
    _queuedReports = <QueuedReport>[];
    _readNotificationIds.clear();
    await _store.remove(StorageKeys.session);
    await _persistFavorites();
    await _persistQueuedReports();
    await _persistReadNotifications();
    notifyListeners();
  }

  Future<bool> toggleFavorite(int routeId) async {
    if (_currentUser == null) {
      return false;
    }
    if (_favoriteRouteIds.contains(routeId)) {
      _favoriteRouteIds.remove(routeId);
    } else {
      _favoriteRouteIds.add(routeId);
    }
    await _persistFavorites();
    notifyListeners();
    return true;
  }

  Future<void> markNotificationRead(int notificationId) async {
    _readNotificationIds.add(notificationId);
    await _persistReadNotifications();
    notifyListeners();
  }

  Future<void> markAllNotificationsRead() async {
    for (final notification in _notifications) {
      _readNotificationIds.add(notification.id);
    }
    await _persistReadNotifications();
    notifyListeners();
  }

  FareEstimate? estimateFare({
    required int routeId,
    required int originStopId,
    required int destinationStopId,
    required String category,
    DateTime? onDate,
  }) {
    final route = routeById(routeId);
    if (route == null) {
      return null;
    }
    return _fareEstimator.estimate(
      route: route,
      originStopId: originStopId,
      destinationStopId: destinationStopId,
      category: category,
      rules: _fareRules,
      onDate: onDate ?? DateTime.now(),
      usedCachedData: !_usingLiveApi,
      lastSyncedAt: _lastSyncedAt,
    );
  }

  Future<QueuedReport> submitReport({
    required ReportType type,
    required String location,
    int? routeId,
    String? busNumber,
    String? seatAvailability,
    String? notes,
  }) async {
    final user = _currentUser;
    if (user == null) {
      throw StateError('Sign in before submitting a community report.');
    }
    final now = DateTime.now();
    final localId = generateLocalId();
    final route = routeId == null ? null : routeById(routeId);
    final report = BusReport(
      id: localId,
      type: type,
      routeId: routeId,
      routeName: route?.name,
      busNumber: busNumber?.trim().isEmpty == true ? null : busNumber?.trim(),
      location: location.trim(),
      seatAvailability: type == ReportType.seatAvailability
          ? seatAvailability
          : null,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      reportedAt: now,
      receivedAt: now,
      source: ReportSource.community,
      status: ReportStatus.queued,
      submittedBy: user.id,
      localId: localId,
    );
    final queued = QueuedReport(
      localId: localId,
      report: report,
      queuedAt: now,
    );
    _queuedReports = <QueuedReport>[queued, ..._queuedReports];
    await _persistQueuedReports();
    notifyListeners();
    await _syncQueuedReports();
    notifyListeners();
    return queued;
  }

  Future<void> syncQueuedReports() async {
    await _syncQueuedReports();
    notifyListeners();
  }

  Future<void> _syncQueuedReports() async {
    if (_queuedReports.isEmpty || !AppConfig.useLiveApi) {
      return;
    }
    final remaining = <QueuedReport>[];
    for (final queued in _queuedReports) {
      try {
        final payload = _reportPayload(queued.report);
        if (queued.report.type == ReportType.seatAvailability) {
          await _api.submitSeatReport(payload);
        } else {
          await _api.submitSighting(payload);
        }
        _reports = <BusReport>[
          queued.report.copyWith(status: ReportStatus.pending),
          ..._reports,
        ];
      } on Object catch (error) {
        remaining.add(
          queued.copyWith(
            attempts: queued.attempts + 1,
            lastError: error is ApiException ? error.message : 'Sync failed.',
          ),
        );
      }
    }
    _queuedReports = remaining;
    await _persistQueuedReports();
  }

  Map<String, dynamic> _reportPayload(BusReport report) {
    return <String, dynamic>{
      'local_operation_id': report.localId ?? report.id,
      'route_id': report.routeId,
      'bus_number': report.busNumber,
      'location': report.location,
      'latitude': report.latitude,
      'longitude': report.longitude,
      'reported_at': report.reportedAt.toUtc().toIso8601String(),
      'notes': report.notes,
      if (report.type == ReportType.seatAvailability)
        'availability_status': report.seatAvailability,
      'source_type': 'community',
    };
  }

  List<Schedule> _remapSchedules(List<BusRoute> routes) {
    final byName = <String, BusRoute>{
      for (final route in routes) route.name.toLowerCase(): route,
    };
    final remapped = <Schedule>[];
    for (final schedule in _schedules) {
      final match = byName[schedule.routeName.toLowerCase()];
      if (match != null) {
        remapped.add(
          schedule.copyWith(routeId: match.id, routeName: match.name),
        );
      }
    }
    return remapped.isEmpty ? _schedules : remapped;
  }

  List<BusReport> _remapReports(List<BusRoute> routes) {
    final byName = <String, BusRoute>{
      for (final route in routes) route.name.toLowerCase(): route,
    };
    return _reports.map((report) {
      final name = report.routeName?.toLowerCase();
      if (name == null) {
        return report;
      }
      final match = byName[name];
      if (match == null) {
        return report;
      }
      return report.copyWith(routeId: match.id, routeName: match.name);
    }).toList(growable: false);
  }

  void _applyBundle(ReferenceBundle bundle) {
    _routes = List<BusRoute>.of(bundle.routes);
    _schedules = List<Schedule>.of(bundle.schedules);
    _fareRules = List<FareRule>.of(bundle.fareRules);
    _announcements = List<Announcement>.of(bundle.announcements);
    _reports = List<BusReport>.of(bundle.reports);
    _notifications = List<AppNotification>.of(bundle.notifications);
    _dataSource = bundle.source;
    _dataGeneratedAt = bundle.generatedAt;
    _lastSyncedAt = bundle.lastSyncedAt;
    _dataVersion = bundle.version;
  }

  void _seedDemoData() {
    _applyBundle(DemoData.bundle());
    unawaited(_persistBundle());
  }

  Future<void> _persistBundle() {
    final bundle = ReferenceBundle(
      routes: _routes,
      schedules: _schedules,
      fareRules: _fareRules,
      announcements: _announcements,
      reports: _reports,
      notifications: _notifications,
      version: _dataVersion,
      generatedAt: _dataGeneratedAt,
      lastSyncedAt: _lastSyncedAt,
      source: _dataSource,
    );
    return _store.setJson(StorageKeys.referenceBundle, bundle.toJson());
  }

  void _loadAccounts() {
    final raw = _store.getJsonList(StorageKeys.accounts);
    _accounts = raw.map(DemoAccount.fromJson).toList(growable: true);
    if (_accounts.isEmpty) {
      _accounts = DemoData.accounts();
      unawaited(_persistAccounts());
    }
  }

  Future<void> _persistAccounts() {
    return _store.setJsonList(
      StorageKeys.accounts,
      _accounts.map((account) => account.toJson()).toList(growable: false),
    );
  }

  void _loadSession() {
    final raw = _store.getJson(StorageKeys.session);
    if (raw == null) {
      return;
    }
    _currentUser = UserAccount.fromJson(raw);
  }

  void _loadFavorites() {
    _favoriteRouteIds
      ..clear()
      ..addAll(
        _store
            .getStringList(StorageKeys.favorites)
            .map(int.tryParse)
            .whereType<int>(),
      );
  }

  Future<void> _persistFavorites() {
    return _store.setStringList(
      StorageKeys.favorites,
      _favoriteRouteIds.map((id) => id.toString()).toList(growable: false),
    );
  }

  void _loadQueuedReports() {
    final raw = _store.getJsonList(StorageKeys.queuedReports);
    _queuedReports = raw.map(QueuedReport.fromJson).toList(growable: true);
  }

  Future<void> _persistQueuedReports() {
    return _store.setJsonList(
      StorageKeys.queuedReports,
      _queuedReports.map((queued) => queued.toJson()).toList(growable: false),
    );
  }

  void _loadReadNotifications() {
    _readNotificationIds
      ..clear()
      ..addAll(
        _store
            .getStringList(StorageKeys.readNotifications)
            .map(int.tryParse)
            .whereType<int>(),
      );
  }

  Future<void> _persistReadNotifications() {
    return _store.setStringList(
      StorageKeys.readNotifications,
      _readNotificationIds.map((id) => id.toString()).toList(growable: false),
    );
  }
}
