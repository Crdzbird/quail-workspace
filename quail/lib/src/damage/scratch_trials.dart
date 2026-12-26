import 'dart:math';
import 'dart:typed_data';

import 'package:quail/src/api/qr_renderer.dart';
import 'package:quail/src/damage/blot.dart';
import 'package:quail/src/damage/finder_zone.dart';
import 'package:quail/src/damage/qr_damage_result.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reference/qr_code.dart';

const int _ppm = 4;

/// Scratches a rendered code until it stops reading (ADR 0047): random
/// dark and light blots of [radius] modules land on the symbol, one at a
/// time, and each trial records the share of modules covered at the last
/// successful read. With [spareFinders], blots keep off the three finder
/// patterns and their separators, which measures error correction alone.
/// Deterministic for a [seed].
QrDamageResult scratchTest(
  QrCode code,
  String text, {
  QrRenderer renderer = const QrRenderer(),
  int trials = 10,
  int seed = 1,
  double radius = 1.5,
  bool spareFinders = false,
}) {
  final random = Random(seed);
  final raster = renderer.geometry(code).rasterize(_ppm);
  final n = code.size;
  final origin = renderer.geometry(code).symbolOrigin(n);
  final survived = <double>[];
  for (var t = 0; t < trials; t++) {
    final gray = Uint8List.fromList(raster.gray);
    final covered = Uint8List(n * n);
    var count = 0;
    while (true) {
      final cx = random.nextDouble() * n;
      final cy = random.nextDouble() * n;
      if (spareFinders && onFinder(cx, cy, radius, n)) {
        continue;
      }
      paintBlot(
        gray,
        raster.width,
        (origin.x + cx) * _ppm,
        (origin.y + cy) * _ppm,
        radius * _ppm,
        random.nextBool() ? 0 : 255,
      );
      final next = count + markCovered(covered, n, cx, cy, radius);
      final frame = FrameView(
        pixels: gray,
        width: raster.width,
        height: raster.height,
      );
      final read = decodeFrame(frame, pipeline: QrReadPipeline.thorough);
      if (read.results.firstOrNull?.text != text) {
        break;
      }
      count = next;
    }
    survived.add(count / (n * n));
  }
  return QrDamageResult(survived);
}
