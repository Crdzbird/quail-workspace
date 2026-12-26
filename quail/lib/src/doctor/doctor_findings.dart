import 'dart:math';

import 'package:quail/src/doctor/qr_finding.dart';
import 'package:quail/src/doctor/qr_problem.dart';
import 'package:quail/src/doctor/symbol_signal.dart';
import 'package:quail/src/doctor/trial_images.dart';
import 'package:quail/src/reader/qr_hint_policy.dart';
import 'package:quail/src/reader/qr_point.dart';
import 'package:quail/src/simulate/gray.dart';

double _unit(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

double _len(QrPoint a, QrPoint b) =>
    sqrt(pow(a.x - b.x, 2) + pow(a.y - b.y, 2));

String _pct(double v) => '${(v * 100).round()}%';

QrFinding _f(QrProblem problem, double severity, String evidence) =>
    QrFinding(problem: problem, severity: severity, evidence: evidence);

/// The findings measured on the [n] by [n] symbol at [corners] in [g]
/// (ADR 0072): module size and perspective against [p], light, contrast,
/// glare and blur from the module samples, and damage from the error
/// correction used ([unusedEcc], 0 when it failed) that the imaging does
/// not explain.
List<QrFinding> symbolFindings(
  Gray g,
  List<QrPoint> corners,
  int n, {
  required double unusedEcc,
  required bool inverted,
  required bool mirrored,
  QrHintPolicy p = const QrHintPolicy(),
}) {
  final s = symbolSignal(inverted ? invertGray(g) : g, corners, n);
  final sides = [
    for (var i = 0; i < 4; i++) _len(corners[i], corners[(i + 1) % 4]),
  ];
  final module = sides.reduce((a, b) => a + b) / 4 / n;
  final ratio = sides.reduce(max) / max(1e-9, sides.reduce(min));
  final small = _unit(
    (p.targetModulePixels - module) /
        (p.targetModulePixels - p.minModulePixels / 2),
  );
  final tilt = _unit((ratio - p.maxPerspective) / 2);
  final dim = _unit((0.5 - s.light) / 0.4);
  final pale = s.light < 0.5 ? 0.0 : _unit((0.6 - s.contrast) / 0.4);
  final glare = _unit((s.washed - 0.01) / 0.1);
  final blur =
      _unit((0.5 - s.modulation) / 0.4) *
      _unit((module - 1.5) / 2.5) *
      (1 - glare);
  final imaging = [small, tilt, dim, pale, glare, blur].reduce(max);
  final damage = _unit((0.75 - unusedEcc) / 0.75) * (1 - imaging);
  return [
    _f(
      QrProblem.tooSmall,
      small,
      '${module.toStringAsFixed(1)} pixels per module',
    ),
    _f(
      QrProblem.tilted,
      tilt,
      'longest side ${ratio.toStringAsFixed(2)} times the shortest',
    ),
    _f(QrProblem.dim, dim, 'paper at ${_pct(s.light)} brightness'),
    _f(QrProblem.lowContrast, pale, 'contrast ${_pct(s.contrast)}'),
    _f(QrProblem.glare, glare, '${_pct(s.washed)} of modules washed out'),
    _f(QrProblem.blurry, blur, 'module modulation ${_pct(s.modulation)}'),
    _f(
      QrProblem.damaged,
      damage,
      unusedEcc <= 0
          ? 'all error correction used up'
          : '${_pct(1 - unusedEcc)} of error correction used',
    ),
    if (inverted)
      _f(QrProblem.inverted, 0.7, 'light modules on a dark background'),
    if (mirrored) _f(QrProblem.mirrored, 0.7, 'a mirror image'),
  ];
}
