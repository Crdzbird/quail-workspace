import 'package:meta/meta.dart';
import 'package:quail/src/doctor/qr_finding.dart';

/// What the scan doctor made of a photo (ADR 0072): whether a live
/// scanner reads it, and the findings, worst first.
@immutable
final class QrDiagnosis {
  /// Creates a diagnosis.
  const factory({
    required bool reads,
    required String? text,
    required double? unusedEcc,
    required List<QrFinding> findings,
  }) = QrDiagnosis._;

  const new _({
    required this.reads,
    required this.text,
    required this.unusedEcc,
    required this.findings,
  });

  /// Whether the live scanning pipeline read the photo as it is.
  final bool reads;

  /// The payload, when the doctor could read it at all, even only after
  /// fixing the photo.
  final String? text;

  /// The share of error correction left unused, when the code decoded.
  final double? unusedEcc;

  /// The findings, most severe first; empty when nothing threatens the
  /// read.
  final List<QrFinding> findings;

  /// The most severe finding, or null when there is none.
  QrFinding? get top => findings.firstOrNull;

  /// Whether the photo reads and nothing threatens the read.
  bool get healthy => reads && findings.isEmpty;
}
