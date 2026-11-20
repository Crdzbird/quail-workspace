import 'dart:math' as math;

import 'package:quail/src/reader/code_geometry.dart';
import 'package:quail/src/reader/qr_hint_policy.dart';
import 'package:quail/src/reader/qr_scan_frame.dart';
import 'package:quail/src/reader/scan_hint.dart';

/// The hints [frame] alone suggests under [p], and the zoom factor that
/// would bring the module size to the target (null when none is needed).
({Set<ScanHint> hints, double? zoom}) frameHints(
  QrScanFrame frame,
  QrHintPolicy p,
) {
  final hints = <ScanHint>{};
  final q = frame.quality;
  if (q != null) {
    if (q.brightness < p.minBrightness || q.contrast < p.minContrast) {
      hints.add(ScanHint.moreLight);
    }
    if (q.glare > p.maxGlare) {
      hints.add(ScanHint.reduceGlare);
    }
    if (q.sharpness < p.minSharpness) {
      hints.add(ScanHint.holdSteady);
    }
  }
  final code = frame.results.firstOrNull;
  final module = code == null ? null : moduleSize(code);
  if (code == null || module == null) {
    return (hints: hints, zoom: null);
  }
  final shorter = math.min(frame.width, frame.height);
  final side = sideLengths(code).reduce(math.max);
  if (module < p.minModulePixels) {
    hints.add(ScanHint.moveCloser);
  }
  if (shorter > 0 && side > p.maxCodeShare * shorter) {
    hints.add(ScanHint.moveBack);
  }
  if (perspectiveRatio(code) > p.maxPerspective) {
    hints.add(ScanHint.tiltLess);
  }
  if (hints.contains(ScanHint.holdSteady) && module >= 2 * p.minModulePixels) {
    hints.add(ScanHint.tryOtherLens);
  }
  final zoom = module < p.targetModulePixels
      ? math.min<double>(8, p.targetModulePixels / module)
      : null;
  return (hints: hints, zoom: zoom);
}
