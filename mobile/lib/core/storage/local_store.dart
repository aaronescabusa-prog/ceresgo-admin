import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StorageKeys {
  const StorageKeys._();

  static const String referenceBundle = 'ceresgo.mobile.reference_bundle.v1';
  static const String session = 'ceresgo.mobile.session.v1';
  static const String accounts = 'ceresgo.mobile.accounts.v1';
  static const String favorites = 'ceresgo.mobile.favorites.v1';
  static const String queuedReports = 'ceresgo.mobile.queued_reports.v1';
  static const String readNotifications =
      'ceresgo.mobile.read_notifications.v1';
}

/// Thin wrapper around shared preferences for JSON and small lists.
///
/// The offline store is limited to reference data, account-specific favorites,
/// read state, and queued submissions as required by the documentation.
class LocalStore {
  LocalStore(this._preferences);

  final SharedPreferences _preferences;

  static Future<LocalStore> open() async {
    final preferences = await SharedPreferences.getInstance();
    return LocalStore(preferences);
  }

  String? getString(String key) => _preferences.getString(key);

  Future<bool> setString(String key, String value) {
    return _preferences.setString(key, value);
  }

  Future<bool> remove(String key) => _preferences.remove(key);

  Map<String, dynamic>? getJson(String key) {
    final raw = _preferences.getString(key);
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return decoded.map((key, value) => MapEntry(key.toString(), value));
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  Future<bool> setJson(String key, Map<String, dynamic> value) {
    return _preferences.setString(key, jsonEncode(value));
  }

  List<String> getStringList(String key) {
    return _preferences.getStringList(key) ?? const <String>[];
  }

  Future<bool> setStringList(String key, List<String> value) {
    return _preferences.setStringList(key, value);
  }

  List<Map<String, dynamic>> getJsonList(String key) {
    final raw = _preferences.getString(key);
    if (raw == null || raw.trim().isEmpty) {
      return const <Map<String, dynamic>>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((item) => item.map((key, value) => MapEntry(key.toString(), value)))
            .toList(growable: false);
      }
    } on FormatException {
      return const <Map<String, dynamic>>[];
    }
    return const <Map<String, dynamic>>[];
  }

  Future<bool> setJsonList(String key, List<Map<String, dynamic>> value) {
    return _preferences.setString(key, jsonEncode(value));
  }
}
