import 'dart:typed_data';

import 'package:quail/src/api/qr_encoder.dart';
import 'package:quail/src/api/qr_renderer.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';

/// A 1280 x 720 gray8 frame with one clear code of [text] at [ppm] pixels
/// per module, off centre, as in the section 8 reader budget.
FrameView benchFrame(String text, {int ppm = 6}) {
  const width = 1280;
  const height = 720;
  final pixels = Uint8List(width * height)..fillRange(0, width * height, 200);
  final raster = const QrRenderer()
      .geometry(const QrEncoder().encode(text))
      .rasterize(ppm);
  const ox = 700;
  const oy = 180;
  for (var y = 0; y < raster.height; y++) {
    pixels.setRange(
      (oy + y) * width + ox,
      (oy + y) * width + ox + raster.width,
      raster.gray,
      y * raster.width,
    );
  }
  return FrameView(pixels: pixels, width: width, height: height);
}

/// Decodes [frame] [runs] times with [pipeline] and returns the p50 and
/// p95 times in microseconds and the share of runs that decoded.
({int p50, int p95, double decoded}) benchDecode(
  FrameView frame,
  QrReadPipeline pipeline, {
  int runs = 100,
}) {
  final micros = <int>[];
  var decoded = 0;
  for (var i = 0; i < runs; i++) {
    final watch = Stopwatch()..start();
    final scan = decodeFrame(frame, pipeline: pipeline);
    micros.add(watch.elapsedMicroseconds);
    decoded += scan.results.isEmpty ? 0 : 1;
  }
  micros.sort();
  int at(int q) => micros[(micros.length - 1) * q ~/ 100];
  return (p50: at(50), p95: at(95), decoded: decoded / runs);
}
