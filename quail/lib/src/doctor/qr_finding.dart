import 'package:meta/meta.dart';
import 'package:quail/src/doctor/qr_problem.dart';

/// One thing the scan doctor found in a photo (ADR 0072): the [problem],
/// how much it threatens the read, and what was measured.
@immutable
final class QrFinding {
  /// Creates a finding.
  const factory({
    required QrProblem problem,
    required double severity,
    required String evidence,
  }) = QrFinding._;

  const new _({
    required this.problem,
    required this.severity,
    required this.evidence,
  });

  /// What is wrong.
  final QrProblem problem;

  /// From 0, harmless, to 1, enough on its own to stop the read.
  final double severity;

  /// What was measured, such as `1.2 pixels per module`.
  final String evidence;

  /// The fix, as a plain sentence.
  String get fix => problem.fix;

  @override
  String toString() =>
      'QrFinding(${problem.name}, ${severity.toStringAsFixed(2)}, '
      '$evidence)';
}
