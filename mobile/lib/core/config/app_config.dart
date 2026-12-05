/// Compile-time configuration for the CeresGo Bohol user app.
///
/// The mobile client is offline-first. By default it runs against the bundled
/// demonstration dataset so the interface can be reviewed without a server.
/// Pass `--dart-define=CERESGO_API_MODE=live` to request published routes and
/// fare rules from the Laravel API.
class AppConfig {
  const AppConfig._();

  static const String appName = 'CeresGo';
  static const String appRegion = 'Bohol';
  static const String version = '0.1.0';

  /// Android emulators reach the host machine through 10.0.2.2. Use
  /// `--dart-define=CERESGO_API_BASE_URL=http://<host>:8000/api/v1` for a
  /// physical device or another environment.
  static const String apiBaseUrl = String.fromEnvironment(
    'CERESGO_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  static const String apiMode = String.fromEnvironment(
    'CERESGO_API_MODE',
    defaultValue: 'demo',
  );

  static bool get useLiveApi => apiMode.toLowerCase() == 'live';

  static const Duration apiTimeout = Duration(seconds: 8);

  static const String demoDataNotice =
      'Demonstration data. Routes, schedules, fares, and community reports are '
      'illustrative only. Validate them with an authorized source before '
      'operational use.';

  static const String communityReportNotice =
      'Community reports are passenger-submitted observations, not official '
      'GPS data. Reports may be delayed or inaccurate and can expire.';

  static const String fareNotice =
      'Fare estimates are shown only when an approved, effective-dated rule '
      'matches the selected trip. If no rule matches, confirm the fare with '
      'the bus operator.';
}
