import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/fingerprint/fingerprint_look.dart';

const String _data = 'https://example.com/pay/4711';

List<String> _payloads() => [
  for (var i = 0; i < 1000; i++) 'https://example.com/item/$i',
];

void main() {
  test('the hash matches a plain FNV-1a and murmur3 reference', () {
    expect(fingerprintHash(''), 0x0578AB1B);
    expect(fingerprintHash('a'), 0x956E1D12);
    expect(fingerprintHash(_data), 0x30A0833F);
    expect(fingerprintHash(_data, salt: 'shop'), 0x823C77FE);
    expect(fingerprintHash('caf\u00e9'), 0xF9DA9D93);
  });

  test('the same payload always gets the same look', () {
    final a = fingerprintArt(_data);
    final b = fingerprintArt(_data);
    expect(b.bits, a.bits);
    expect(b.features, a.features);
    expect(b.style, a.style);
    expect(b.brushes, a.brushes);
    expect(b.background, a.background);
    expect(fingerprintArt(_data, salt: 'shop').bits, isNot(a.bits));
    expect(a.features, hasLength(5));
    expect(a.code().data, _data);
  });

  test('payloads one character apart look different', () {
    final looks = [for (final p in _payloads()) fingerprintArt(p)];
    final bits = looks.map((l) => l.bits).toSet();
    expect(bits.length, 882);
    var same = 0;
    var features = 0;
    for (var i = 1; i < looks.length; i++) {
      same += looks[i].bits == looks[i - 1].bits ? 1 : 0;
      for (var f = 0; f < 5; f++) {
        features += looks[i].features[f] == looks[i - 1].features[f] ? 0 : 1;
      }
    }
    expect(same, 0);
    expect(features / (looks.length - 1), closeTo(4.108, 0.001));
    for (var b = 0; b < 12; b++) {
      final ones = looks.where((l) => l.bits >> b & 1 == 1).length;
      expect(ones, inInclusiveRange(470, 540), reason: 'bit $b');
    }
  });

  test('all 4096 looks keep 4.5:1 and the safe envelope', () {
    final code = const QrEncoder().encode(_data);
    for (var bits = 0; bits < 4096; bits++) {
      final look = fingerprintLook(_data, bits, bits);
      final ratio = brushContrast(
        look.brushes.foreground,
        look.background.brush,
      )!.ratio;
      expect(ratio, greaterThanOrEqualTo(4.5), reason: '$bits');
      expect(
        QrSafeEnvelope(code: code, contrast: ratio).check(look.style),
        isEmpty,
        reason: '$bits',
      );
    }
  });

  testWidgets('every shape, eye, palette and pattern reads back', (
    tester,
  ) async {
    final misses = await tester.runAsync(() async {
      final failed = <int>[];
      for (var i = 0; i < 32; i++) {
        final bits = i % 8 | (i ~/ 8) << 3 | i << 5 | (i % 4) << 10;
        final look = fingerprintLook(_data, bits, bits & 0xFFF);
        final frame = await decodeImageBytes(
          await codePng(look.code(), size: 360),
        );
        if (decodeFrame(frame).results.firstOrNull?.text != _data) {
          failed.add(bits);
        }
      }
      for (final p in _payloads().take(16)) {
        final frame = await decodeImageBytes(
          await codePng(fingerprintArt(p).code(), size: 360),
        );
        if (decodeFrame(frame).results.firstOrNull?.text != p) {
          failed.add(-1);
        }
      }
      return failed;
    });
    expect(misses, isEmpty);
  });
}
