import 'package:quail/src/doctor/doctor_trials.dart';
import 'package:quail/src/doctor/photo_gray.dart';
import 'package:quail/src/doctor/qr_diagnosis.dart';
import 'package:quail/src/doctor/qr_finding.dart';
import 'package:quail/src/doctor/qr_problem.dart';
import 'package:quail/src/doctor/trial_findings.dart';
import 'package:quail/src/doctor/unseen_findings.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_hint_policy.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reader/qr_read_result.dart';
import 'package:quail/src/simulate/gray.dart';

List<QrFinding> _ranked(List<QrFinding> all) {
  final best = <QrProblem, QrFinding>{};
  for (final f in all) {
    final had = best[f.problem];
    best[f.problem] = had == null || f.severity > had.severity ? f : had;
  }
  return [
    for (final f in best.values)
      if (f.severity >= 0.1) f,
  ]..sort((a, b) => b.severity.compareTo(a.severity));
}

({DoctorTrial trial, QrReadResult result})? _rescue(Gray gray) {
  for (final t in doctorTrials) {
    final r = findSymbol(t.apply(gray));
    if (r != null && r.isValid) {
      return (trial: t, result: r);
    }
  }
  return null;
}

/// Explains why [photo] fails to read, or how close it is to failing
/// (ADR 0072). It reads the photo with [pipeline], as a live scanner
/// would, then looks harder: the still image pipeline finds the symbol,
/// or trial changes (inverting, mirroring, evening out the light,
/// stretching the contrast, sharpening, zooming in) make it decode, and
/// the first that does points at a cause. The symbol's module size,
/// perspective, light, contrast, glare, blur and used error correction
/// are measured against [policy]; error correction used up while the
/// photo itself looks fine means damage. Findings under 0.1 are left out.
QrDiagnosis diagnoseScan(
  FrameView photo, {
  QrReadPipeline pipeline = QrReadPipeline.balanced,
  QrHintPolicy policy = const QrHintPolicy(),
}) {
  final live = decodeFrame(photo, pipeline: pipeline).results;
  final gray = photoGray(photo);
  final direct = findSymbol(gray);
  final rescue = direct != null && direct.isValid ? null : _rescue(gray);
  final found = rescue?.result ?? direct;
  final valid = found != null && found.isValid;
  return QrDiagnosis(
    reads: live.any((r) => r.isValid),
    text: valid ? found.text : null,
    unusedEcc: valid ? found.info.unusedEcc : null,
    findings: _ranked([
      ...measuredFindings(gray, found, rescue?.trial, policy),
      if (found == null) ...unseenFindings(photo, policy),
    ]),
  );
}
