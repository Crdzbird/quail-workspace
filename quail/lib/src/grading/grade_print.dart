import 'dart:math';

import 'package:quail/src/geometry/qr_homography.dart';
import 'package:quail/src/grading/ideal_pattern.dart';
import 'package:quail/src/grading/photo_luma.dart';
import 'package:quail/src/grading/qr_print_grade.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_point.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';

double _len(QrPoint a, QrPoint b) =>
    sqrt(pow(a.x - b.x, 2) + pow(a.y - b.y, 2));

double _at(List<double> sorted, double share) =>
    sorted[(share * (sorted.length - 1)).round()];

/// Grades the print quality of the code in [photo] (ADR 0062): it reads the
/// code, samples every module centre and a ring of quiet zone through the
/// symbol's corners, and measures contrast, modulation, axial
/// non-uniformity, unused error correction and damage to the fixed
/// patterns. Grid non-uniformity, reflectance margin and calibrated
/// reflectance need a verifier and are not measured.
QrPrintGrade gradePrint(FrameView photo) {
  final r = decodeFrame(
    photo,
    pipeline: QrReadPipeline.stillImage,
  ).results.firstOrNull;
  final version = r?.info.version;
  if (r == null || r.text == null || version == null) {
    return const QrPrintGrade(
      text: null,
      contrast: 0,
      modulation: 0,
      axialNonUniformity: 1,
      unusedEcc: 0,
      patternDamage: 99,
    );
  }
  final n = version * 4 + 17;
  final [c0, c1, c2, c3] = r.corners;
  final xPitch = (_len(c0, c1) + _len(c3, c2)) / 2 / n;
  final yPitch = (_len(c0, c3) + _len(c1, c2)) / 2 / n;
  final h = QrHomography.fromCorners(r.corners);
  final radius = ((xPitch + yPitch) / 12).floor();
  double sample(double mx, double my) {
    final p = h.map(mx / n, my / n);
    return lumaAround(photo, p.x, p.y, radius);
  }

  final modules = [
    for (var y = 0; y < n; y++)
      for (var x = 0; x < n; x++) sample(x + 0.5, y + 0.5),
  ];
  final quiet = [
    for (var i = -1; i <= n; i++) ...[
      sample(i + 0.5, -0.5),
      sample(i + 0.5, n + 0.5),
      sample(-0.5, i + 0.5),
      sample(n + 0.5, i + 0.5),
    ],
  ];
  final light = _at([...modules, ...quiet]..sort(), 0.95);
  final dark = _at([...modules]..sort(), 0.05);
  final contrast = light - dark;
  final threshold = (light + dark) / 2;
  final scale = contrast <= 0 ? 0.0 : 2 / contrast;
  final mods = [for (final m in modules) (m - threshold).abs() * scale]..sort();
  var damage = 0;
  for (var y = 0; y < n; y++) {
    for (var x = 0; x < n; x++) {
      final ideal = idealPattern(x, y, n);
      if (ideal != null && (modules[y * n + x] < threshold) != ideal) {
        damage++;
      }
    }
  }
  return QrPrintGrade(
    text: r.text,
    contrast: contrast,
    modulation: _at(mods, 0.10),
    axialNonUniformity: (xPitch - yPitch).abs() / ((xPitch + yPitch) / 2),
    unusedEcc: r.info.unusedEcc ?? 0,
    patternDamage: damage,
  );
}
