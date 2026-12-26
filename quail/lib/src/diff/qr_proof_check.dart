import 'package:meta/meta.dart';
import 'package:quail/src/reference/qr_code.dart';

/// How a photographed print proof compares with the code it should show
/// (ADR 0089), module by module.
@immutable
final class QrProofCheck {
  /// Creates a check.
  const factory({
    required QrCode expected,
    required String? text,
    required bool readable,
    required List<({int x, int y})> mismatches,
  }) = QrProofCheck._;

  const new _({
    required this.expected,
    required this.text,
    required this.readable,
    required this.mismatches,
  });

  /// The code the proof should show.
  final QrCode expected;

  /// What the proof's code reads as, or null.
  final String? text;

  /// Whether a code was found and read in the photo.
  final bool readable;

  /// Modules whose colour in the photo differs from [expected], row by
  /// row; empty when the photo did not read.
  final List<({int x, int y})> mismatches;

  /// Whether the proof read and matched [expected] in every module.
  bool get passes => readable && mismatches.isEmpty;
}
