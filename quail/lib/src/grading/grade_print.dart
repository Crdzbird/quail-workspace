import 'package:quail/src/grading/ideal_pattern.dart';
import 'package:quail/src/grading/module_samples.dart';
import 'package:quail/src/grading/qr_print_grade.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';

double _at(List<double> sorted, double share) =>
    sorted[(share * (sorted.length - 1)).round()];

/// Grades the print quality of the code in [photo] (ADR 0062): it reads the
/// code, samples every module centre and a ring of quiet zone through the
/// symbol's corners, and measures contrast, modulation, axial
/// non-uniformity, unused error correction and damage to the fixed
/// patterns. Grid non-uniformity, reflectance margin and calibrated
/// reflectance need a verifier and are not measured.
QrPrintGrade gradePrint(FrameView photo) {
  final r = decodeFrame(
    photo,
    pipeline: QrReadPipeline.stillImage,
  ).results.firstOrNull;
  final version = r?.info.version;
  if (r == null || r.text == null || version == null) {
    return const QrPrintGrade(
      text: null,
      contrast: 0,
      modulation: 0,
      axialNonUniformity: 1,
      unusedEcc: 0,
      patternDamage: 99,
    );
  }
  final n = version * 4 + 17;
  final (:modules, :quiet, :xPitch, :yPitch) = moduleSamples(
    photo,
    r.corners,
    n,
  );
  final light = _at([...modules, ...quiet]..sort(), 0.95);
  final dark = _at([...modules]..sort(), 0.05);
  final contrast = light - dark;
  final threshold = (light + dark) / 2;
  final scale = contrast <= 0 ? 0.0 : 2 / contrast;
  final mods = [for (final m in modules) (m - threshold).abs() * scale]..sort();
  var damage = 0;
  for (var y = 0; y < n; y++) {
    for (var x = 0; x < n; x++) {
      final ideal = idealPattern(x, y, n);
      if (ideal != null && (modules[y * n + x] < threshold) != ideal) {
        damage++;
      }
    }
  }
  return QrPrintGrade(
    text: r.text,
    contrast: contrast,
    modulation: _at(mods, 0.10),
    axialNonUniformity: (xPitch - yPitch).abs() / ((xPitch + yPitch) / 2),
    unusedEcc: r.info.unusedEcc ?? 0,
    patternDamage: damage,
  );
}
