import 'package:quail/src/analyzer/qr_scan_check.dart';
import 'package:quail/src/analyzer/qr_scan_flag.dart';
import 'package:quail/src/analyzer/qr_scan_reason.dart';
import 'package:quail/src/analyzer/qr_scan_verdict.dart';

/// The scannability analyzer's report on a drawn code (R6, ADR 0022).
final class QrScannabilityReport {
  /// Creates a report from [reasons].
  const factory(
    List<QrScanReason> reasons, {
    Set<QrScanFlag> flags,
    int wrongModules,
    int hiddenModules,
  }) = QrScannabilityReport._;

  const new _(
    this.reasons, {
    this.flags = const {},
    this.wrongModules = 0,
    this.hiddenModules = 0,
  });

  /// Every check that was run.
  final List<QrScanReason> reasons;

  /// Risks reported without a score.
  final Set<QrScanFlag> flags;

  /// Data modules whose centre is drawn in the wrong colour.
  final int wrongModules;

  /// Data modules hidden under a logo.
  final int hiddenModules;

  int get _smallest =>
      reasons.fold(1000, (m, r) => r.margin < m ? r.margin : m);

  /// 0 to 100: a tenth of the smallest margin, at least 1 unless a check
  /// fails.
  int get score => switch (_smallest) {
    0 => 0,
    final m when m < 10 => 1,
    final m => m ~/ 10,
  };

  /// The overall verdict: failing when a check fails, risky when one is
  /// past its warning threshold.
  QrScanVerdict get verdict => switch (_smallest) {
    0 => QrScanVerdict.failing,
    < 500 => QrScanVerdict.risky,
    _ => QrScanVerdict.ok,
  };

  /// The reason for [check], or null when it was not run.
  QrScanReason? reason(QrScanCheck check) {
    for (final r in reasons) {
      if (r.check == check) {
        return r;
      }
    }
    return null;
  }

  /// The reasons that are not ok, smallest margin first.
  List<QrScanReason> get problems => [
    for (final r in reasons)
      if (r.verdict != QrScanVerdict.ok) r,
  ]..sort((a, b) => a.margin.compareTo(b.margin));

  /// A copy with [extra] reasons and [moreFlags] added.
  QrScannabilityReport adding(
    List<QrScanReason> extra, [
    Set<QrScanFlag> moreFlags = const {},
  ]) => QrScannabilityReport(
    [...reasons, ...extra],
    flags: {...flags, ...moreFlags},
    wrongModules: wrongModules,
    hiddenModules: hiddenModules,
  );
}
