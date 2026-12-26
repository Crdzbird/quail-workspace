import 'dart:typed_data';

import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/screen/screen_contrast.dart';

List<int> _apart(Uint8List a, Uint8List b) => [
  for (var i = 0; i < a.length; i++) (a[i] - b[i]).abs(),
];

List<int> _offMedian(Uint8List a) {
  final sorted = [...a]..sort();
  final median = sorted[sorted.length ~/ 2];
  return [for (final v in a) (v - median).abs()];
}

/// The text of an invisible screen code in consecutive camera
/// [captures], grey pixels [width] by [height] (ADR 0086), or null.
/// Dark modules flicker and light ones do not, so it reads where pixels
/// changed: first the most each pixel changed between consecutive
/// captures, then each pair, then each capture's distance from its
/// median grey, which finds the code on a flat background even when every
/// capture caught the same frames.
String? readScreenCode(List<Uint8List> captures, int width, int height) {
  final pairs = [
    for (var k = 0; k + 1 < captures.length; k++)
      _apart(captures[k], captures[k + 1]),
  ];
  final most = pairs.isEmpty
      ? null
      : [
          for (var i = 0; i < width * height; i++)
            pairs.map((p) => p[i]).reduce((a, b) => a > b ? a : b),
        ];
  final candidates = [?most, ...pairs, ...captures.map(_offMedian)];
  for (final change in candidates) {
    final image = changeImage(change, width, height);
    if (image == null) {
      continue;
    }
    final read = decodeFrame(
      FrameView(pixels: image, width: width, height: height),
      pipeline: QrReadPipeline.thorough,
    ).results.firstOrNull;
    if (read?.text case final text?) {
      return text;
    }
  }
  return null;
}
