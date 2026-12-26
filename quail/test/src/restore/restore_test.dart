import 'dart:convert';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/reference/reference_encoder.dart';
import 'package:quail/src/reference/segment_factory.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import 'damaged_photo.dart';

const List<String> _payloads = [
  'https://example.com/menu/v1',
  'HELLO WORLD 2026',
  '4006381333931',
  'Caf\u00e9 cr\u00e8me, 3,50 EUR',
  'WIFI:S:quail;T:WPA;P:secret;;',
  'https://example.com/a/very/long/path/with/many/parts?id=12345&ref=abc',
];

String? _reads(QrCode code) {
  final r = const QrRenderer().geometry(code).rasterize(4);
  final frame = FrameView(pixels: r.gray, width: r.width, height: r.height);
  return decodeFrame(frame).results.firstOrNull?.text;
}

void main() {
  setUpAll(useCore);

  test('a damaged photo of a quail code restores module for module', () {
    var (read, exact, total) = (0, 0, 0);
    for (final (i, text) in _payloads.indexed) {
      for (final ecc in EccLevel.values) {
        for (final minVersion in [1, 6]) {
          total++;
          final options = EncodeOptions(ecc: ecc, minVersion: minVersion);
          final code = QrEncoder(options: options).encode(text);
          final seed = i * 10 + ecc.index + minVersion;
          final r = restoreCode(damagedPhoto(code, seed));
          read += r == null ? 0 : 1;
          exact += r?.code == code ? 1 : 0;
          expect(r?.text, anyOf(isNull, text));
        }
      }
    }
    expect(total, 48);
    expect(read, greaterThanOrEqualTo(40));
    expect(exact, read);
  });

  test('the replacement reads, and the damage is listed', () {
    const text = 'https://example.com/menu/v1';
    final code = const QrEncoder(options: EncodeOptions(minVersion: 4))
        .encode(text);
    final r = restoreCode(damagedPhoto(code, 3))!;
    expect(r.code, code);
    expect(_reads(r.code), text);
    expect(r.damaged, isNotEmpty);
    expect(r.damagedShare, lessThan(0.03));
    for (final m in r.damaged) {
      expect(m.x, inInclusiveRange(0, code.size - 1));
    }
    final clean = restoreCode(damagedPhoto(code, 3, blots: 0))!;
    expect(clean.code, code);
    expect(clean.damaged.length, lessThan(r.damaged.length));
  });

  test('other encoders: byte segments restore, other splits do not', () {
    const options = EncodeOptions(minVersion: 4);
    for (final (i, text) in _payloads.indexed) {
      final b = utf8.encode(text);
      final bytes = encodeSegments([makeBytes(b)], options);
      final eci = encodeSegments([makeEci(26), makeBytes(b)], options);
      final split = encodeSegments([
        makeBytes(b.sublist(0, 3)),
        makeBytes(b.sublist(3)),
      ], options);
      for (final code in [bytes, eci]) {
        final r = restoreCode(damagedPhoto(code, i))!;
        expect(r.code, code, reason: text);
        expect(r.damagedShare, lessThan(0.03));
      }
      final r = restoreCode(damagedPhoto(split, i))!;
      expect(r.code, isNot(split));
      expect(r.damagedShare, greaterThan(0.05));
    }
  });

  test('a photo with no code restores nothing', () {
    final blank = FrameView(pixels: Uint8List(64 * 64), width: 64, height: 64);
    expect(restoreCode(blank), isNull);
  });
}
