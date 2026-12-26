import 'package:meta/meta.dart';
import 'package:quail/src/grading/qr_grade.dart';

/// How well a photographed code is printed (ADR 0062): the parameters of
/// ISO/IEC 15415 that a photo can show, each with its value and grade, and
/// the overall grade, the worst of them. Not a certified verifier: the
/// photo's light and lens stand in for a calibrated reader.
@immutable
final class QrPrintGrade {
  /// Creates a grade.
  const factory({
    required String? text,
    required double contrast,
    required double modulation,
    required double axialNonUniformity,
    required double unusedEcc,
    required int patternDamage,
  }) = QrPrintGrade._;

  const new _({
    required this.text,
    required this.contrast,
    required this.modulation,
    required this.axialNonUniformity,
    required this.unusedEcc,
    required this.patternDamage,
  });

  /// The decoded text, or null when the code did not decode (grade F).
  final String? text;

  /// Symbol contrast: brightest minus darkest reflectance, 0 to 1.
  final double contrast;

  /// The 10th percentile of module modulation, 0 to 1.
  final double modulation;

  /// Difference between module width and height, relative to their mean.
  final double axialNonUniformity;

  /// Share of error correction left unused, 0 to 1.
  final double unusedEcc;

  /// Finder, separator and timing modules that read the wrong colour.
  final int patternDamage;

  /// Grade of [contrast]: A 0.70, B 0.55, C 0.40, D 0.20.
  QrGrade get contrastGrade => QrGrade.of(contrast, [0.70, 0.55, 0.40, 0.20]);

  /// Grade of [modulation]: A 0.50, B 0.40, C 0.30, D 0.20.
  QrGrade get modulationGrade =>
      QrGrade.of(modulation, [0.50, 0.40, 0.30, 0.20]);

  /// Grade of [axialNonUniformity]: A 0.06, B 0.08, C 0.10, D 0.12.
  QrGrade get axialGrade => QrGrade.of(axialNonUniformity, [
    0.06,
    0.08,
    0.10,
    0.12,
  ], lowerIsBetter: true);

  /// Grade of [unusedEcc]: A 0.62, B 0.50, C 0.37, D 0.25.
  QrGrade get unusedEccGrade => QrGrade.of(unusedEcc, [0.62, 0.50, 0.37, 0.25]);

  /// Grade of [patternDamage], quail's own scale: A none, B 1, C 2, D 4.
  QrGrade get patternGrade =>
      QrGrade.of(patternDamage.toDouble(), [0, 1, 2, 4], lowerIsBetter: true);

  /// The overall grade, the worst parameter, F when it did not decode.
  QrGrade get overall => text == null
      ? QrGrade.f
      : [
          contrastGrade,
          modulationGrade,
          axialGrade,
          unusedEccGrade,
          patternGrade,
        ].reduce((a, b) => a.index < b.index ? a : b);
}
