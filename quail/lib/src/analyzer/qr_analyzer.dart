import 'dart:typed_data';

import 'package:quail/src/analyzer/analysis_call.dart';
import 'package:quail/src/analyzer/concave.dart';
import 'package:quail/src/analyzer/drawn_checks.dart';
import 'package:quail/src/analyzer/qr_scan_flag.dart';
import 'package:quail/src/analyzer/qr_scannability_report.dart';
import 'package:quail/src/api/qr_geometry.dart';
import 'package:quail/src/api/qr_renderer.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/api/silhouette_kind.dart';
import 'package:quail/src/core/run_off.dart';
import 'package:quail/src/reference/qr_code.dart';

/// Judges how likely a styled code is to scan (R6, ADR 0022): the core
/// measures the drawn geometry; contrast and the drawn module size come
/// from the caller, who knows the colours and the size.
final class QrAnalyzer {
  /// Creates an analyzer for codes drawn with [style].
  const factory({QrStyle style}) = QrAnalyzer._;

  const new _({this.style = const QrStyle()});

  /// The style the codes are drawn with.
  final QrStyle style;

  /// Analyzes [code] drawn with [style] and the excavation [hidden] (from
  /// `solveLogo`). Pass [geometry] when it is already built. [contrast] is
  /// the worst WCAG ratio between dark and light modules and
  /// [modulePixels] the drawn device pixels per module; each is checked
  /// only when given.
  QrScannabilityReport analyze(
    QrCode code, {
    QrGeometry? geometry,
    Uint8List? hidden,
    double? contrast,
    double? modulePixels,
    bool inverted = false,
    bool unmeasuredBrush = false,
  }) {
    final drawn =
        geometry ?? QrRenderer(style: style).geometry(code, hidden: hidden);
    final shape = style.silhouette;
    return analyzeGeometry(code, drawn, hidden).adding(
      [
        if (contrast != null) contrastReason(contrast),
        if (modulePixels != null) modulePixelsReason(modulePixels),
      ],
      {
        if (shape.kind == SilhouetteKind.polygon && isConcave(shape.points))
          QrScanFlag.concaveOutline,
        if (inverted) QrScanFlag.inverted,
        if (unmeasuredBrush) QrScanFlag.unmeasuredBrush,
      },
    );
  }

  /// Runs [analyze] on a short-lived isolate.
  Future<QrScannabilityReport> analyzeInBackground(
    QrCode code, {
    Uint8List? hidden,
    double? contrast,
    double? modulePixels,
    bool inverted = false,
    bool unmeasuredBrush = false,
  }) => runOff(
    () => analyze(
      code,
      hidden: hidden,
      contrast: contrast,
      modulePixels: modulePixels,
      inverted: inverted,
      unmeasuredBrush: unmeasuredBrush,
    ),
  );
}
