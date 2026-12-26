import 'dart:math';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/layers/layer_sample.dart';
import 'package:quail/src/simulate/blur.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const List<String> _texts = [
  'https://example.com/layers/one',
  'second layer, blue chroma 0002',
  'third layer, red chroma 000003',
];

FrameView _rgba(Uint8List px, int w) =>
    FrameView(pixels: px, width: w, height: w, format: QrPixelFormat.rgba8888);

Uint8List _spoil(Uint8List rgba, int w, int radius, double noise) {
  final random = Random(11);
  final out = Uint8List.fromList(rgba);
  for (var c = 0; c < 3; c++) {
    final plane = Uint8List.fromList([
      for (var i = 0; i < w * w; i++) rgba[4 * i + c],
    ]);
    final soft = blur((px: plane, w: w, h: w), radius).px;
    for (var i = 0; i < w * w; i++) {
      final g =
          sqrt(-2 * log(1 - random.nextDouble())) *
          cos(2 * pi * random.nextDouble());
      out[4 * i + c] = (soft[i] + g * noise).round().clamp(0, 255);
    }
  }
  return out;
}

void main() {
  setUpAll(useCore);

  test('three layers share one version and read back', () {
    final layers = colorLayers(_texts[0], _texts[1], _texts[2]);
    expect(layers.codes.map((c) => c.version).toSet(), hasLength(1));
    final colors = {
      for (var y = 0; y < layers.size; y++)
        for (var x = 0; x < layers.size; x++) layers.colorAt(x, y),
    };
    expect(colors, hasLength(8));
    final r = layers.rasterize(6);
    expect(readColorLayers(_rgba(r.rgba, r.width)), _texts);
  });

  test('mild blur and colour noise still read all three', () {
    final layers = colorLayers(_texts[0], _texts[1], _texts[2]);
    final r = layers.rasterize(6);
    final spoiled = _spoil(r.rgba, r.width, 1, 8);
    expect(spoiled, isNot(r.rgba));
    expect(readColorLayers(_rgba(spoiled, r.width)), _texts);
  });

  test('in grey only the first layer is there', () {
    final layers = colorLayers(_texts[0], _texts[1], _texts[2]);
    final r = layers.rasterize(6);
    final gray = grayOf(_rgba(r.rgba, r.width));
    final frame = FrameView(pixels: gray, width: r.width, height: r.width);
    final reads = decodeFrame(frame).results;
    expect(reads.map((e) => e.text), [_texts[0]]);
    expect(readColorLayers(frame), [_texts[0], null, null]);
  });

  test('the SVG has a path per colour', () {
    final layers = colorLayers('a', 'b', 'c');
    final svg = colorLayersSvg(layers);
    expect(svg, startsWith('<svg xmlns="http://www.w3.org/2000/svg"'));
    expect('<path '.allMatches(svg), hasLength(8));
    expect(svg, contains('viewBox="0 0 29 29"'));
  });
}
