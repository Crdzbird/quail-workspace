import 'package:quail/src/doctor/qr_finding.dart';
import 'package:quail/src/doctor/qr_problem.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/measure_frame.dart';
import 'package:quail/src/reader/qr_hint_policy.dart';

/// The findings for a [photo] in which no code was found, even after the
/// trials (ADR 0072): that, and too little light when the frame's mean
/// brightness is under the minimum of [p].
List<QrFinding> unseenFindings(FrameView photo, QrHintPolicy p) {
  final q = measureFrame(photo);
  return [
    const QrFinding(
      problem: QrProblem.notFound,
      severity: 0.5,
      evidence: 'no code found',
    ),
    if (q.brightness < p.minBrightness)
      QrFinding(
        problem: QrProblem.dim,
        severity: 1 - q.brightness / p.minBrightness / 2,
        evidence: 'mean brightness ${q.brightness.round()} of 255',
      ),
  ];
}
