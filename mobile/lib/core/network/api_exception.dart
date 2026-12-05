class ApiException implements Exception {
  ApiException(
    this.message, {
    this.statusCode,
    this.errors = const <String, List<String>>{},
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>> errors;

  bool get isUnauthenticated => statusCode == 401;

  bool get isForbidden => statusCode == 403;

  bool get isValidationFailure => statusCode == 422;

  @override
  String toString() => 'ApiException($statusCode): $message';
}
