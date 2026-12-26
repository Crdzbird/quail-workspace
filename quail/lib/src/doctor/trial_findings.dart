import 'dart:math';

import 'package:quail/src/doctor/doctor_findings.dart';
import 'package:quail/src/doctor/doctor_trials.dart';
import 'package:quail/src/doctor/qr_finding.dart';
import 'package:quail/src/doctor/qr_problem.dart';
import 'package:quail/src/reader/qr_hint_policy.dart';
import 'package:quail/src/reader/qr_read_result.dart';
import 'package:quail/src/simulate/gray.dart';

/// The findings measured on [found] in [gray] (ADR 0072), its corners
/// mapped back from trial [t]'s image when a trial made it decode, with
/// the trial's own finding first: at least 0.5, more when the measurement
/// agrees.
List<QrFinding> measuredFindings(
  Gray gray,
  QrReadResult? found,
  DoctorTrial? t,
  QrHintPolicy p,
) {
  final version = found?.info.version;
  if (found == null || version == null) {
    return const [];
  }
  final measured = symbolFindings(
    gray,
    t == null
        ? found.corners
        : [for (final c in found.corners) t.back(c, gray)],
    version * 4 + 17,
    unusedEcc: t == null && found.isValid ? found.info.unusedEcc ?? 1 : 0,
    inverted: found.info.inverted != (t?.problem == QrProblem.inverted),
    mirrored: found.info.mirrored != (t?.problem == QrProblem.mirrored),
    p: p,
  );
  return [
    if (t != null)
      QrFinding(
        problem: t.problem,
        severity: measured
            .where((f) => f.problem == t.problem)
            .fold(0.5, (s, f) => max(s, f.severity)),
        evidence: 'reads after ${t.label}',
      ),
    ...measured,
  ];
}
