import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Local-only password hashing for the demonstration account store.
///
/// Production authentication belongs to the Laravel API, which uses Laravel's
/// secure password hashing. This helper exists so the offline demo never keeps
/// a plaintext password on the device.
class PasswordHasher {
  const PasswordHasher._();

  static String hash(String email, String password) {
    final normalizedEmail = email.trim().toLowerCase();
    final input = '$normalizedEmail::$password::ceresgo-demo-v1';
    return sha256.convert(utf8.encode(input)).toString();
  }

  static bool verify(String email, String password, String expectedHash) {
    return hash(email, password) == expectedHash;
  }
}
