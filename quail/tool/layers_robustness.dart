import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/simulate/blur.dart';
import 'package:quail/src/simulate/resample.dart';

Uint8List _plane(Uint8List rgba, int c) => Uint8List.fromList([
  for (var i = 0; i < rgba.length ~/ 4; i++) rgba[4 * i + c],
]);

String _reads(Uint8List rgba, int w, int radius, double noise, double scale) {
  final random = Random(5);
  final planes = [
    for (var c = 0; c < 3; c++)
      shrink(blur((px: _plane(rgba, c), w: w, h: w), radius), scale),
  ];
  final s = planes.first.w;
  final out = Uint8List(s * s * 4)..fillRange(0, s * s * 4, 255);
  for (var c = 0; c < 3; c++) {
    for (var i = 0; i < s * s; i++) {
      final g =
          sqrt(-2 * log(1 - random.nextDouble())) *
          cos(2 * pi * random.nextDouble());
      out[4 * i + c] = (planes[c].px[i] + g * noise).round().clamp(0, 255);
    }
  }
  final r = readColorLayers(
    FrameView(pixels: out, width: s, height: s, format: QrPixelFormat.rgba8888),
  );
  return r.map((t) => t == null ? '-' : 'y').join();
}

/// Which of the three layers read under blur, colour noise and shrinking:
/// `dart run tool/layers_robustness.dart` (ADR 0077).
void main() {
  final texts = [
    'https://example.com/layers/one',
    'second layer, blue chroma 0002',
    'third layer, red chroma 000003',
  ];
  final layers = colorLayers(texts[0], texts[1], texts[2]);
  stdout.writeln('version ${layers.codes.first.version}');
  final r = layers.rasterize(8);
  for (final noise in <double>[0, 8, 16, 24, 32]) {
    final row = [
      for (final radius in [0, 1, 2, 3, 4, 5])
        'blur ${radius / 4}: ${_reads(r.rgba, r.width, radius, noise, 1)}',
    ];
    stdout.writeln('noise $noise: ${row.join(', ')}');
  }
  final plain = const QrRenderer().geometry(layers.codes.first).rasterize(8);
  final plainReads = [
    for (final radius in [0, 1, 2, 3, 4, 5])
      decodeFrame(
            FrameView(
              pixels: blur((
                px: plain.gray,
                w: plain.width,
                h: plain.width,
              ), radius).px,
              width: plain.width,
              height: plain.width,
            ),
            pipeline: QrReadPipeline.stillImage,
          ).results.firstOrNull?.text ==
          texts.first,
  ];
  stdout.writeln('plain first layer under blur 0 to 1.25: $plainReads');
  final average = Uint8List.fromList([
    for (var i = 0; i < r.width * r.width; i++)
      (r.rgba[4 * i] + r.rgba[4 * i + 1] + r.rgba[4 * i + 2]) ~/ 3,
  ]);
  final avg = decodeFrame(
    FrameView(pixels: average, width: r.width, height: r.width),
  ).results.map((e) => e.text).toList();
  stdout.writeln('grey by plain average reads: $avg');
  for (final ppm in [6, 5, 4, 3, 2.5, 2]) {
    stdout.writeln(
      '$ppm px per module: ${_reads(r.rgba, r.width, 0, 0, ppm / 8)}, '
      'noise 8: ${_reads(r.rgba, r.width, 0, 8, ppm / 8)}',
    );
  }
}
