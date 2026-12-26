import 'package:quail/src/colorin/qr_color_in_page.dart';
import 'package:quail/src/colorin/qr_coloring_check.dart';
import 'package:quail/src/doctor/diagnose_scan.dart';
import 'package:quail/src/doctor/doctor_trials.dart';
import 'package:quail/src/doctor/photo_gray.dart';
import 'package:quail/src/grading/module_samples.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';

double _split(List<double> samples) {
  var t = 0.5;
  for (var round = 0; round < 8; round++) {
    final low = samples.where((v) => v < t).toList();
    final high = samples.where((v) => v >= t).toList();
    if (low.isEmpty || high.isEmpty) {
      return t;
    }
    t =
        (low.reduce((a, b) => a + b) / low.length +
            high.reduce((a, b) => a + b) / high.length) /
        2;
  }
  return t;
}

/// Checks a [photo] of [page] coloured in (ADR 0081). It reads the photo
/// with the still image pipeline; whether or not that decodes, it finds
/// the symbol as the scan doctor does (keeping symbols found but not
/// decoded), samples every cell centre as print grading does, splits the
/// samples halfway between the mean colour and the mean paper (two-means,
/// since crayon is lighter than ink), and lists the cells that differ
/// from the code: marked cells left light and light cells coloured. When
/// the page does not read and no cell is to blame, or the symbol is not
/// found, the scan doctor's diagnosis says what is wrong with the photo.
QrColoringCheck checkColoring(FrameView photo, QrColorInPage page) {
  final decoded = decodeFrame(
    photo,
    pipeline: QrReadPipeline.stillImage,
  ).results.where((r) => r.isValid).firstOrNull;
  final found = decoded ?? findSymbol(photoGray(photo));
  final symbol = found?.info.version == page.code.version ? found : null;
  final reads = decoded != null && symbol != null;
  final n = page.size;
  final missed = <(int, int)>[];
  final stray = <(int, int)>[];
  if (symbol != null) {
    final (:modules, :quiet, xPitch: _, yPitch: _) = moduleSamples(
      photo,
      symbol.corners,
      n,
    );
    final threshold = _split([...modules, ...quiet]);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final wanted = page.code.isDark(x, y);
        if (wanted != modules[y * n + x] < threshold) {
          (wanted ? missed : stray).add((x, y));
        }
      }
    }
  }
  final blameless = symbol == null || (missed.isEmpty && stray.isEmpty);
  return QrColoringCheck(
    reads: reads,
    text: decoded?.text,
    located: symbol != null,
    missed: missed,
    stray: stray,
    diagnosis: !reads && blameless ? diagnoseScan(photo) : null,
  );
}
