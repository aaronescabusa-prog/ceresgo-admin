import 'package:ceresgo_mobile/core/storage/local_store.dart';
import 'package:ceresgo_mobile/data/demo/demo_data.dart';
import 'package:ceresgo_mobile/data/models/bus_report.dart';
import 'package:ceresgo_mobile/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppState state;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final store = await LocalStore.open();
    state = AppState(store);
    await state.initialize();
  });

  test('initialization loads the demonstration reference bundle', () {
    expect(state.isInitialized, isTrue);
    expect(state.routes, isNotEmpty);
    expect(state.schedules, isNotEmpty);
    expect(state.fareRules, isNotEmpty);
    expect(state.announcements, isNotEmpty);
    expect(state.dataSource, 'demo');
    expect(state.lastSyncedAt, isNotNull);
  });

  test('registration creates a User account and persists the session', () async {
    final error = await state.register(
      name: 'Test Passenger',
      email: 'test.passenger@example.test',
      password: 'strongpass123',
      phone: '+63 900 000 0000',
      passengerCategory: 'student',
    );

    expect(error, isNull);
    expect(state.isSignedIn, isTrue);
    expect(state.currentUser?.role, 'user');
    expect(state.currentUser?.passengerCategory, 'student');
  });

  test('seeded demonstration account signs in with the documented password', () async {
    final error = await state.login(
      email: DemoData.demoEmail,
      password: DemoData.demoPassword,
    );

    expect(error, isNull);
    expect(state.currentUser?.email, DemoData.demoEmail);

    final wrongPassword = await state.login(
      email: DemoData.demoEmail,
      password: 'wrong-password',
    );
    expect(wrongPassword, isNotNull);
  });

  test('favorites and queued reports are account-scoped and cleared on logout',
      () async {
    await state.login(
      email: DemoData.demoEmail,
      password: DemoData.demoPassword,
    );

    final changed = await state.toggleFavorite(1);
    expect(changed, isTrue);
    expect(state.favoriteRoutes.map((route) => route.id), contains(1));

    final queued = await state.submitReport(
      type: ReportType.sighting,
      routeId: 1,
      location: 'Tagbilaran City terminal',
      notes: 'Test report',
    );
    expect(queued.localId, isNotEmpty);
    expect(state.queuedReportCount, 1);
    expect(
      state.reports.any((report) => report.localId == queued.localId),
      isTrue,
    );

    await state.logout();
    expect(state.isSignedIn, isFalse);
    expect(state.favoriteRoutes, isEmpty);
    expect(state.queuedReportCount, 0);
  });
}
