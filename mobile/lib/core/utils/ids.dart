import 'dart:math';

/// Generates a client-side UUID v4 for queued offline records.
///
/// The same identifier is reused as the idempotency key when a queued report is
/// retried, so duplicate submissions are avoided.
String generateLocalId() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  String hex(int value) => value.toRadixString(16).padLeft(2, '0');
  final buffer = StringBuffer();
  for (var index = 0; index < bytes.length; index++) {
    if (index == 4 || index == 6 || index == 8 || index == 10) {
      buffer.write('-');
    }
    buffer.write(hex(bytes[index]));
  }
  return buffer.toString();
}
