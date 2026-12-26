import 'package:quail_trust/quail_trust.dart';
import 'package:test/test.dart';

List<int> _seed(int n) => List.generate(32, (i) => (i * 13 + n * 29) % 256);

Future<(QrHandshake, QrHandshake)> _pair(int a, int b) async => (
  await QrHandshake.start('Ana: ana@quail.example', seed: _seed(a)),
  await QrHandshake.start('Ben: ben@quail.example', seed: _seed(b)),
);

Future<void> _run(QrHandshake a, QrHandshake b, int rounds) async {
  for (var i = 0; i < rounds; i++) {
    await b.scan(a.code);
    await a.scan(b.code);
  }
}

void main() {
  test('both scan orders finish with the same digits', () async {
    final (a, b) = await _pair(1, 2);
    await _run(a, b, 2);
    expect((a.step, b.step), (QrHandshakeStep.done, QrHandshakeStep.done));
    expect((a.received, b.received), (b.payload, a.payload));
    expect(a.digits, matches(RegExp(r'^\d{6}$')));
    expect(a.digits, b.digits);
    final (c, d) = await _pair(3, 4);
    final (offerC, offerD) = (c.code, d.code);
    expect(await c.scan(offerD), QrHandshakeStep.answer);
    expect(await d.scan(offerC), QrHandshakeStep.answer);
    await _run(c, d, 2);
    expect((c.received, d.received), (d.payload, c.payload));
    expect(c.digits, d.digits);
    expect(c.digits, isNot(a.digits));
  });

  test('a man in the middle shows different digits', () async {
    final (a, b) = await _pair(1, 2);
    final toAna = await QrHandshake.start('Mallory', seed: _seed(5));
    final toBen = await QrHandshake.start('Mallory', seed: _seed(6));
    await _run(a, toAna, 2);
    await _run(toBen, b, 2);
    expect((a.step, b.step), (QrHandshakeStep.done, QrHandshakeStep.done));
    expect((a.received, b.received), ('Mallory', 'Mallory'));
    expect(a.digits, toAna.digits);
    expect(b.digits, toBen.digits);
    expect(a.digits, isNot(b.digits));
  });

  test('swapped keys, changed payloads and reflections are refused', () async {
    final (a, b) = await _pair(1, 2);
    final (_, other) = await _pair(1, 7);
    await a.scan(b.code);
    expect(await a.scan((await _answered(other)).code), QrHandshakeStep.failed);
    expect(a.failure, QrHandshakeFailure.keyMismatch);
    final (c, d) = await _pair(1, 2);
    await d.scan(c.code);
    await c.scan(d.code);
    final confirm = c.code;
    final cut = confirm.substring(0, confirm.length - 3);
    final last = confirm[confirm.length - 3] == '0' ? '1' : '0';
    final changed = '$cut$last${confirm.substring(confirm.length - 2)}';
    expect(await d.scan(changed), QrHandshakeStep.failed);
    expect(d.failure, QrHandshakeFailure.tampered);
    final e = await QrHandshake.start('Eve', seed: _seed(8));
    await e.scan(e.code);
    expect(await e.scan(e.code), QrHandshakeStep.failed);
    expect(e.failure, QrHandshakeFailure.reflected);
    final f = await QrHandshake.start('Fay', seed: _seed(9));
    for (final text in ['https://example.com', 'QHS:', 'QHS:00', e.code]) {
      expect(await f.scan(text), isNot(QrHandshakeStep.failed));
    }
  });
}

Future<QrHandshake> _answered(QrHandshake h) async {
  final peer = await QrHandshake.start('peer', seed: _seed(11));
  await h.scan(peer.code);
  return h;
}
