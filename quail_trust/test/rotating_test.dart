import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:quail_trust/quail_trust.dart';
import 'package:test/test.dart';

final QrRotatingCode _codes = QrRotatingCode(
  utf8.encode('a shared secret of 32 bytes long'),
);

void main() {
  test('HMAC-SHA256 matches RFC 4231 test 2', () async {
    final mac = await Hmac.sha256().calculateMac(
      utf8.encode('what do ya want for nothing?'),
      secretKey: SecretKey(utf8.encode('Jefe')),
    );
    expect(
      mac.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
      '5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843',
    );
  });

  test('codes change with the window and expire', () async {
    final t = DateTime.utc(2027, 1, 15, 10, 0, 3);
    final now = await _codes.payloadAt('TICKET 42', t);
    final later = await _codes.payloadAt(
      'TICKET 42',
      t.add(const Duration(seconds: 10)),
    );
    expect(now, isNot(later));
    expect(now, startsWith('TICKET 42\nqr1.${_codes.windowAt(t)}.'));
    expect(_codes.left(t), const Duration(seconds: 7));
    final ok = await _codes.verify(now, now: t);
    expect((ok.status, ok.payload), (QrRotationStatus.current, 'TICKET 42'));
    final skewed = await _codes.verify(
      now,
      now: t.add(const Duration(seconds: 12)),
    );
    expect(skewed.status, QrRotationStatus.current);
    final old = await _codes.verify(
      now,
      now: t.add(const Duration(minutes: 1)),
    );
    expect(old.status, QrRotationStatus.expired);
  });

  test('changed, foreign and plain codes are told apart', () async {
    final t = DateTime.utc(2027, 1, 15, 10);
    final link = await _codes.payloadAt('https://example.com/t/42', t);
    expect(link, contains('/t/42#qr1.'));
    final changed = link.replaceFirst('/42', '/43');
    expect(
      (await _codes.verify(changed, now: t)).status,
      QrRotationStatus.forged,
    );
    final other = QrRotatingCode(
      utf8.encode('another secret, 32 bytes long!!'),
    );
    expect((await other.verify(link, now: t)).status, QrRotationStatus.forged);
    expect(
      (await _codes.verify('TICKET 42', now: t)).status,
      QrRotationStatus.notRotating,
    );
  });
}
