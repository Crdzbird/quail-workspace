import 'dart:convert';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/glyph/polygon_fill.dart';
import 'package:quail/src/simulate/blur.dart';
import 'package:quail/src/simulate/gray.dart';
import 'package:quail/src/simulate/resample.dart';
import 'package:quail/src/watermark/crc16.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const String _text = 'https://example.com/watermark/0045';

FrameView _view(Gray g) => FrameView(pixels: g.px, width: g.w, height: g.h);

Gray _gray(({Uint8List gray, int width}) r) =>
    (px: r.gray, w: r.width, h: r.width);

void main() {
  setUpAll(useCore);
  late final code = const QrEncoder(
    options: EncodeOptions(minVersion: 5, maxVersion: 5),
  ).encode(_text);
  final message = utf8.encode('quail');

  test('the watermark reads back and the code reads as before', () {
    expect(crc16('123456789'.codeUnits), 0x29B1);
    expect(watermarkCapacity(code), 6);
    final marked = _gray(watermarkCode(code, message).rasterize(10));
    expect(readWatermark(_view(marked)), message);
    final read = decodeFrame(_view(marked)).results.single;
    final plain = const QrRenderer().geometry(code).rasterize(10);
    final clean = decodeFrame(
      FrameView(pixels: plain.gray, width: plain.width, height: plain.height),
    ).results.single;
    expect(read.text, _text);
    expect(read.info.unusedEcc, clean.info.unusedEcc);
  });

  test('mild blur and shrinking keep it', () {
    final marked = _gray(watermarkCode(code, message).rasterize(10));
    expect(readWatermark(_view(blur(marked, 2))), message);
    expect(readWatermark(_view(shrink(marked, 0.4))), message);
  });

  test('plain codes carry none, and long messages are refused', () {
    for (var i = 0; i < 4; i++) {
      final c = const QrEncoder().encode('https://example.com/plain/$i');
      final r = const QrRenderer().geometry(c).rasterize(6);
      final frame = FrameView(pixels: r.gray, width: r.width, height: r.width);
      expect(readWatermark(frame), isNull);
    }
    expect(() => watermarkCode(code, Uint8List(7)), throwsArgumentError);
    expect(() => watermarkCode(code, const []), throwsArgumentError);
  });

  test('polygons and SVG show the notches', () {
    final mark = watermarkCode(code, message, notch: 0.25);
    final polygons = mark.polygons(quietZone: 0);
    for (final kind in [1, 2]) {
      final at = mark.notches.indexed
          .firstWhere((e) => e.$2 == kind && code.modules[e.$1] == 1)
          .$1;
      final (x, y) = (at % code.size + 0.1, at ~/ code.size + 0.1);
      expect(insidePolygons(polygons, x + 0.4, y + 0.4), isTrue);
      expect(insidePolygons(polygons, x, y), kind == 2);
      expect(insidePolygons(polygons, x + 0.8, y), kind == 1);
    }
    final svg = watermarkSvg(mark);
    expect(svg, contains('viewBox="0 0 45 45"'));
    expect('Z'.allMatches(svg), hasLength(polygons.length));
  });
}
