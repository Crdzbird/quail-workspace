import 'dart:math';
import 'dart:typed_data';

import 'package:quail/src/doctor/photo_gray.dart';
import 'package:quail/src/doctor/qr_problem.dart';
import 'package:quail/src/doctor/trial_images.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/qr_point.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reader/qr_read_result.dart';
import 'package:quail/src/simulate/gray.dart';

/// A change that may make a photo read, the problem it points at, and how
/// points in the changed image map back to the photo.
typedef DoctorTrial = ({
  QrProblem problem,
  String label,
  Gray Function(Gray g) apply,
  QrPoint Function(QrPoint p, Gray g) back,
});

QrPoint _same(QrPoint p, Gray g) => p;

int _side(Gray g) => min(min(g.w, g.h), 1365);

Gray _zoom(Gray g) {
  final s = _side(g);
  final (x0, y0) = ((g.w - s) ~/ 2, (g.h - s) ~/ 2);
  final px = Uint8List(s * s);
  for (var y = 0; y < s; y++) {
    px.setRange(y * s, y * s + s, g.px, (y0 + y) * g.w + x0);
  }
  return enlargeGray((px: px, w: s, h: s), 3);
}

/// The trials, in the order they are tried; the first that makes the
/// photo decode names the cause.
final List<DoctorTrial> doctorTrials = [
  (
    problem: QrProblem.inverted,
    label: 'inverting',
    apply: invertGray,
    back: _same,
  ),
  (
    problem: QrProblem.mirrored,
    label: 'mirroring',
    apply: mirrorGray,
    back: (p, g) => QrPoint(g.w - 1 - p.x, p.y),
  ),
  (
    problem: QrProblem.glare,
    label: 'evening out the light',
    apply: flattenGray,
    back: _same,
  ),
  (
    problem: QrProblem.dim,
    label: 'stretching the contrast',
    apply: stretchGray,
    back: _same,
  ),
  (
    problem: QrProblem.blurry,
    label: 'sharpening',
    apply: sharpenGray,
    back: _same,
  ),
  (
    problem: QrProblem.tooSmall,
    label: 'zooming in',
    apply: _zoom,
    back: (p, g) => QrPoint(
      (p.x / 3).round() + (g.w - _side(g)) ~/ 2,
      (p.y / 3).round() + (g.h - _side(g)) ~/ 2,
    ),
  ),
];

final QrReadPipeline _search = QrReadPipeline([
  for (final p in QrReadPipeline.stillImage.passes) p.withErrors(),
], budget: QrReadPipeline.stillImage.budget);

/// The best symbol in [g] for the doctor: a decoded one first, then one
/// found but not decoded whose version is known; null when there is none.
QrReadResult? findSymbol(Gray g) {
  final all = decodeFrame(grayFrame(g), pipeline: _search).results;
  return all.where((r) => r.isValid).firstOrNull ??
      all.where((r) => r.info.version != null).firstOrNull;
}
