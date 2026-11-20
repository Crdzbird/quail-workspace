import 'package:meta/meta.dart';
import 'package:quail/src/analyzer/qr_scan_check.dart';
import 'package:quail/src/analyzer/qr_scan_verdict.dart';

/// One judged check of the scannability analyzer (ADR 0022).
@immutable
final class QrScanReason {
  /// Creates a reason.
  const factory({
    required QrScanCheck check,
    required double value,
    required double ideal,
    required double warn,
    required double fail,
    required int margin,
  }) = QrScanReason._;

  const new _({
    required this.check,
    required this.value,
    required this.ideal,
    required this.warn,
    required this.fail,
    required this.margin,
  });

  /// What was checked.
  final QrScanCheck check;

  /// The measured value, in the unit [check] describes.
  final double value;

  /// Where the check is ideal.
  final double ideal;

  /// Where it starts to warn.
  final double warn;

  /// Where it fails.
  final double fail;

  /// 0 at or past [fail], 500 at [warn], 1000 at [ideal].
  final int margin;

  /// This check's verdict on its own.
  QrScanVerdict get verdict => switch (margin) {
    0 => QrScanVerdict.failing,
    < 500 => QrScanVerdict.risky,
    _ => QrScanVerdict.ok,
  };

  @override
  bool operator ==(Object other) =>
      other is QrScanReason &&
      other.check == check &&
      other.value == value &&
      other.margin == margin;

  @override
  int get hashCode => Object.hash(check, value, margin);

  @override
  String toString() =>
      '${check.name} ${value.toStringAsFixed(2)} '
      '(warn ${warn.toStringAsFixed(2)}, fail ${fail.toStringAsFixed(2)})';
}
