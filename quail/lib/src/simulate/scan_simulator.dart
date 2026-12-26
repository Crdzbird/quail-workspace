import 'dart:math';

import 'package:quail/src/api/qr_renderer.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/simulate/blur.dart';
import 'package:quail/src/simulate/gray.dart';
import 'package:quail/src/simulate/light.dart';
import 'package:quail/src/simulate/qr_condition.dart';
import 'package:quail/src/simulate/qr_simulation.dart';
import 'package:quail/src/simulate/resample.dart';
import 'package:quail/src/simulate/warp.dart';

const int _ppm = 8;

Gray _apply(Gray g, QrCondition c, double level, Random random) => switch (c) {
  QrCondition.blur => blur(g, (level * _ppm / 2).round()),
  QrCondition.tilt => tilt(g, level),
  QrCondition.glare => glare(g, level),
  QrCondition.dim => dim(g, level, random),
  QrCondition.distance => shrink(g, level / _ppm),
};

/// Renders [code] with [renderer] and reads it under each of [conditions]
/// at every level (ADR 0048), with [pipeline] as a live scanner would.
/// Deterministic for a [seed].
QrSimulation simulateScan(
  QrCode code,
  String text, {
  QrRenderer renderer = const QrRenderer(),
  Set<QrCondition> conditions = const {...QrCondition.values},
  QrReadPipeline pipeline = QrReadPipeline.balanced,
  int seed = 1,
}) {
  final random = Random(seed);
  final raster = renderer.geometry(code).rasterize(_ppm);
  final base = padded((
    px: raster.gray,
    w: raster.width,
    h: raster.height,
  ), raster.width ~/ 4);
  bool reads(Gray g) =>
      decodeFrame(
        FrameView(pixels: g.px, width: g.w, height: g.h),
        pipeline: pipeline,
      ).results.firstOrNull?.text ==
      text;
  return QrSimulation({
    for (final c in QrCondition.values)
      if (conditions.contains(c))
        c: [for (final l in c.levels) reads(_apply(base, c, l, random))],
  });
}
