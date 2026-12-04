import 'dart:convert';

import 'package:crypto/crypto.dart';

abstract final class DosebellIds {
  static const int notificationIdLimit = 0x7fffffff;

  static String doseId(String medicationId, int scheduledUtcMillis) {
    final digest = sha256
        .convert(utf8.encode('$medicationId|$scheduledUtcMillis'))
        .bytes;
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final buffer = StringBuffer();

    for (var i = 0; i < digest.length && buffer.length < 15; i++) {
      buffer.write(chars[digest[i] % chars.length]);
    }

    return buffer.toString();
  }

  static int notificationId(String doseId, String kind) {
    final digest = sha256.convert(utf8.encode('$doseId|$kind')).bytes;
    var value = 0;
    for (final byte in digest.take(4)) {
      value = ((value << 8) | byte) & notificationIdLimit;
    }
    return value == 0 ? 1 : value;
  }

  static String testDoseId() => 'testdose0000001';
}
