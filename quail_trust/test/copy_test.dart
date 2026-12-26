import 'dart:math';
import 'dart:typed_data';

import 'package:quail/internal.dart';
import 'package:quail/quail.dart';
import 'package:quail_trust/quail_trust.dart';
import 'package:quail_trust/src/copy_pattern.dart';
import 'package:quail_trust/src/copy_simulation.dart';
import 'package:test/test.dart';

const String _text = 'https://example.com/item/0001';
final List<int> _secret = List.generate(32, (i) => i * 7 + 3);

FrameView _frame(Gray g) => FrameView(pixels: g.px, width: g.w, height: g.h);

int _differ(Uint8List a, Uint8List b) =>
    [for (var i = 0; i < a.length; i++) a[i] != b[i]].where((d) => d).length;

void main() {
  late final code = copyProtect(_text, _secret);
  late final r = code.rasterize(4);
  late final digital = (px: r.gray, w: r.width, h: r.height);

  test('the patch comes from the secret and the text', () {
    final a = copyPattern(_secret, _text, 784);
    expect(copyPattern(_secret, _text, 784), a);
    expect(a.where((c) => c == 1).length, inInclusiveRange(340, 444));
    final other = copyPattern([..._secret.skip(1), 9], _text, 784);
    expect(_differ(a, other), inInclusiveRange(340, 444));
    expect(_differ(a, copyPattern(_secret, '$_text?', 784)), greaterThan(300));
  });

  test('the patch fills a centre square the solver cleared', () {
    expect(code.code.ecc, EccLevel.high);
    expect((code.code.version, code.box, code.side), (4, 7, 28));
    expect(code.hidden.where((h) => h == 1).length, 49);
    final s = code.boxStart * code.code.size + code.boxStart;
    expect(code.hidden[s], 1);
    expect(code.hidden[s - 1], 0);
    expect(r.width, (code.code.size + 8) * 16);
    final read = decodeFrame(_frame(digital)).results.first.text;
    expect(read, _text);
    expect(() => copyProtect(_text, _secret, box: 6), throwsArgumentError);
  });

  test('a photographed original passes and a photocopy does not', () {
    for (var t = 0; t < 2; t++) {
      final random = Random(t);
      final printed = simulatePrint(digital, random);
      Gray shoot(Gray g) => simulateCamera(g, random, scale: 3 / 4);
      final original = checkCopy(_frame(shoot(printed)), _secret);
      final copy = checkCopy(
        _frame(shoot(simulateCopy(printed, random))),
        _secret,
      );
      expect(original.text, _text);
      expect(original.verdict, QrCopyVerdict.original);
      expect(copy.text, _text);
      expect(copy.verdict, QrCopyVerdict.copy);
      expect(original.score - copy.score, greaterThan(0.02));
      expect(original.correlation, greaterThan(copy.correlation));
    }
  });

  test('a wrong secret, a plain code and a blank photo fail', () {
    final perfect = checkCopy(_frame(digital), _secret);
    expect(perfect.score, greaterThan(0.99));
    final wrong = checkCopy(_frame(digital), [1, 2, 3]);
    expect(wrong.score, lessThan(0.3));
    expect(wrong.verdict, QrCopyVerdict.copy);
    final plain = const QrRenderer()
        .geometry(const QrEncoder().encode(_text))
        .rasterize(8);
    final check = checkCopy(
      FrameView(pixels: plain.gray, width: plain.width, height: plain.height),
      _secret,
    );
    expect((check.text, check.verdict), (_text, QrCopyVerdict.copy));
    final long = const QrEncoder(options: EncodeOptions(ecc: EccLevel.low))
        .encode('7' * 2000);
    final big = const QrRenderer().geometry(long).rasterize(4);
    final huge = checkCopy(
      FrameView(pixels: big.gray, width: big.width, height: big.height),
      _secret,
    );
    expect((huge.score, huge.verdict), (0, QrCopyVerdict.copy));
    final blank = FrameView(pixels: Uint8List(64 * 64), width: 64, height: 64);
    expect(checkCopy(blank, _secret).verdict, QrCopyVerdict.unreadable);
  });
}
