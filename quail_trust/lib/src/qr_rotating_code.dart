import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:quail_trust/src/qr_rotation_result.dart';
import 'package:quail_trust/src/qr_rotation_status.dart';
import 'package:quail_trust/src/sig_format.dart';

final RegExp _tail = RegExp(r'[#\n]qr1\.(\d{1,15})\.([A-Za-z0-9_-]{16})$');

/// Codes that change every [period] (ADR 0055): the payload carries its
/// time window and a 12 byte HMAC-SHA256 tag keyed with [secret], so a
/// screenshot stops working once its window has passed. The issuer and the
/// checker share the secret, as with one-time password apps.
final class QrRotatingCode {
  /// Creates codes keyed with [secret] (16 bytes or more).
  factory(List<int> secret, {Duration period}) = QrRotatingCode._;

  new _(this.secret, {this.period = const Duration(seconds: 10)});

  /// The shared secret.
  final List<int> secret;

  /// How long each code lasts.
  final Duration period;

  /// The time window of [time].
  int windowAt(DateTime time) =>
      time.millisecondsSinceEpoch ~/ period.inMilliseconds;

  /// Time until the code of [time] changes.
  Duration left(DateTime time) => Duration(
    milliseconds:
        period.inMilliseconds -
        time.millisecondsSinceEpoch % period.inMilliseconds,
  );

  Future<String> _tag(String payload, int window) async {
    final mac = await Hmac.sha256().calculateMac(
      utf8.encode('quail-rot-v1\n$window\n$payload'),
      secretKey: SecretKey(secret),
    );
    return b64(mac.bytes.sublist(0, 12));
  }

  /// [payload] tagged for the window of [time].
  Future<String> payloadAt(String payload, DateTime time) async {
    final window = windowAt(time);
    final web = RegExp('^https?://', caseSensitive: false).hasMatch(payload);
    final join = web && !payload.contains('#') ? '#' : '\n';
    return '$payload${join}qr1.$window.${await _tag(payload, window)}';
  }

  /// Checks [scanned] at [now], accepting [skew] windows either side.
  Future<QrRotationResult> verify(
    String scanned, {
    DateTime? now,
    int skew = 1,
  }) async {
    final m = _tail.firstMatch(scanned);
    if (m == null) {
      return QrRotationResult(QrRotationStatus.notRotating, payload: scanned);
    }
    final payload = scanned.substring(0, m.start);
    final window = int.parse(m.group(1)!);
    if (await _tag(payload, window) != m.group(2)) {
      return QrRotationResult(QrRotationStatus.forged, payload: payload);
    }
    final age = windowAt(now ?? DateTime.now()) - window;
    return QrRotationResult(
      age.abs() <= skew ? QrRotationStatus.current : QrRotationStatus.expired,
      payload: payload,
      window: window,
    );
  }
}
