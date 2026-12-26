import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const String _text = 'https://example.com/picture';

FrameView _gradient(int s) => FrameView(
  pixels: Uint8List.fromList([
    for (var y = 0; y < s; y++)
      for (var x = 0; x < s; x++) ((x + y) * 255 ~/ (2 * s)),
  ]),
  width: s,
  height: s,
);

QrCode _code() =>
    const QrEncoder(options: EncodeOptions(ecc: EccLevel.high)).encode(_text);

void main() {
  setUpAll(useCore);

  test('a picture shows through and still reads', () {
    final code = _code();
    final p = pictureCode(code, _text, _gradient(300));
    expect(p.reads, isTrue);
    expect(p.protection, 0);
    expect(p.side, 3 * code.size);
    final strict = pictureCode(code, _text, _gradient(300), cameraBlur: 0.3);
    expect((strict.protection, strict.reads), (1, true));
    var differs = 0;
    for (var y = 0; y < code.size; y++) {
      for (var x = 0; x < code.size; x++) {
        final module = code.modules[y * code.size + x];
        for (var j = 0; j < 3; j++) {
          for (var i = 0; i < 3; i++) {
            differs += p.cells[(3 * y + j) * p.side + 3 * x + i] != module
                ? 1
                : 0;
          }
        }
      }
    }
    expect(differs, greaterThan(p.side * p.side ~/ 10));
  });

  test('centres always keep the module colour', () {
    final code = _code();
    final p = pictureCode(code, _text, _gradient(120));
    for (var y = 0; y < code.size; y++) {
      for (var x = 0; x < code.size; x++) {
        expect(
          p.cells[(3 * y + 1) * p.side + 3 * x + 1],
          code.modules[y * code.size + x],
        );
      }
    }
  });

  test('flat pictures read too', () {
    for (final v in [0, 128, 255]) {
      final flat = FrameView(
        pixels: Uint8List(64 * 64)..fillRange(0, 64 * 64, v),
        width: 64,
        height: 64,
      );
      expect(pictureCode(_code(), _text, flat).reads, isTrue);
    }
  });
}
