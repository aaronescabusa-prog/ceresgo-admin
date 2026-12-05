import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../data/models/announcement.dart';
import '../../data/models/bus_report.dart';
import '../../data/models/bus_route.dart';
import '../../data/models/fare.dart';
import '../../data/models/schedule.dart';
import 'api_exception.dart';

/// Thin client for the documented `/api/v1` surface.
///
/// The Laravel scaffold currently exposes published routes, route details,
/// fare matrices, and fare rules. Methods for the remaining documented
/// endpoints are included so the mobile client can adopt them without a
/// rewrite once they are implemented.
class CeresGoApi {
  CeresGoApi({
    required this.baseUrl,
    http.Client? client,
    this.timeout = const Duration(seconds: 8),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final http.Client _client;
  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
    final uri = Uri.parse('$base$path');
    if (query == null || query.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: <String, String>{
      ...uri.queryParameters,
      ...query,
    });
  }

  Map<String, String> get _headers {
    return <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final uri = _uri(path, query);
    late http.Response response;
    try {
      if (method == 'GET') {
        response = await _client
            .get(uri, headers: _headers)
            .timeout(timeout);
      } else {
        response = await _client
            .post(uri, headers: _headers, body: jsonEncode(body ?? const {}))
            .timeout(timeout);
      }
    } on TimeoutException {
      throw ApiException('The CeresGo API did not respond in time.');
    } on http.ClientException {
      throw ApiException('Could not reach the CeresGo API.');
    } on Exception {
      throw ApiException('Could not reach the CeresGo API.');
    }

    dynamic decoded;
    if (response.body.trim().isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        throw ApiException(
          'The CeresGo API returned an unreadable response.',
          statusCode: response.statusCode,
        );
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final map = decoded is Map ? decoded : const <String, dynamic>{};
      final errors = <String, List<String>>{};
      final rawErrors = map['errors'];
      if (rawErrors is Map) {
        rawErrors.forEach((key, value) {
          if (value is List) {
            errors[key.toString()] =
                value.map((item) => item.toString()).toList(growable: false);
          } else if (value != null) {
            errors[key.toString()] = <String>[value.toString()];
          }
        });
      }
      throw ApiException(
        map['message']?.toString() ?? 'The CeresGo API request failed.',
        statusCode: response.statusCode,
        errors: errors,
      );
    }

    return decoded;
  }

  List<dynamic> _dataList(dynamic decoded) {
    if (decoded is List) {
      return decoded;
    }
    if (decoded is Map) {
      final data = decoded['data'];
      if (data is List) {
        return data;
      }
      if (data is Map) {
        return <dynamic>[data];
      }
    }
    return const <dynamic>[];
  }

  Future<List<BusRoute>> fetchRoutes() async {
    final decoded = await _send(
      'GET',
      'routes',
      query: const <String, String>{'per_page': '100'},
    );
    return _dataList(decoded)
        .whereType<Map>()
        .map((item) => BusRoute.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ))
        .toList(growable: false);
  }

  Future<List<FareRule>> fetchFareRules() async {
    final decoded = await _send(
      'GET',
      'fare-rules',
      query: const <String, String>{'per_page': '100'},
    );
    return _dataList(decoded)
        .whereType<Map>()
        .map((item) => FareRule.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ))
        .toList(growable: false);
  }

  Future<List<Schedule>> fetchSchedules({int? routeId}) async {
    final decoded = await _send(
      'GET',
      'schedules',
      query: <String, String>{
        if (routeId != null) 'route_id': '$routeId',
      },
    );
    return _dataList(decoded)
        .whereType<Map>()
        .map((item) => Schedule.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ))
        .toList(growable: false);
  }

  Future<List<Announcement>> fetchAnnouncements() async {
    final decoded = await _send('GET', 'announcements');
    return _dataList(decoded)
        .whereType<Map>()
        .map((item) => Announcement.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ))
        .toList(growable: false);
  }

  Future<List<BusReport>> fetchBusReports() async {
    final decoded = await _send('GET', 'bus-reports');
    return _dataList(decoded)
        .whereType<Map>()
        .map((item) => BusReport.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ))
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final decoded = await _send(
      'POST',
      'auth/login',
      body: <String, dynamic>{
        'email': email,
        'password': password,
        'device_name': 'ceresgo-mobile',
      },
    );
    if (decoded is Map<String, dynamic>) {
      final token = decoded['token']?.toString();
      if (token != null && token.isNotEmpty) {
        _token = token;
      }
      return decoded;
    }
    throw ApiException('The CeresGo API returned an unexpected sign-in response.');
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final decoded = await _send(
      'POST',
      'auth/register',
      body: <String, dynamic>{
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'password_confirmation': password,
        'device_name': 'ceresgo-mobile',
      },
    );
    if (decoded is Map<String, dynamic>) {
      final token = decoded['token']?.toString();
      if (token != null && token.isNotEmpty) {
        _token = token;
      }
      return decoded;
    }
    throw ApiException(
      'The CeresGo API returned an unexpected registration response.',
    );
  }

  Future<void> logout() async {
    await _send('POST', 'auth/logout');
    _token = null;
  }

  Future<void> submitSighting(Map<String, dynamic> payload) async {
    await _send('POST', 'bus-sightings', body: payload);
  }

  Future<void> submitSeatReport(Map<String, dynamic> payload) async {
    await _send('POST', 'seat-reports', body: payload);
  }

  Future<void> addFavorite(int routeId) async {
    await _send(
      'POST',
      'favorites',
      body: <String, dynamic>{'route_id': routeId},
    );
  }

  Future<void> removeFavorite(int routeId) async {
    await _send(
      'POST',
      'favorites',
      body: <String, dynamic>{'route_id': routeId, '_method': 'DELETE'},
    );
  }
}
