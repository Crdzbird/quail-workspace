import 'package:quail/src/analyzer/qr_scan_check.dart';
import 'package:quail/src/analyzer/qr_scan_reason.dart';
import 'package:quail/src/analyzer/scan_margin.dart';

/// Contrast ratio judged ideal: every envelope code read at 4.5 in the
/// contrast sweep, clean and captured (benchmarks/analyzer-m9.md).
const double contrastIdeal = 4.5;

/// Contrast ratio under which the analyzer warns; the envelope's minimum.
const double contrastWarn = 3;

/// Contrast ratio at which the analyzer fails a code: 50 of 120 captures
/// read at 1.5.
const double contrastFail = 1.5;

/// Device pixels per module judged ideal.
const double modulePixelsIdeal = 4;

/// Device pixels per module under which the analyzer warns; the
/// envelope's minimum.
const double modulePixelsWarn = 3;

/// Device pixels per module at which the analyzer fails a code: a module
/// under three quarters of a pixel cannot be drawn.
const double modulePixelsFail = 0.75;

QrScanReason _reason(
  QrScanCheck check,
  double v,
  double i,
  double w,
  double f,
) => QrScanReason(
  check: check,
  value: v,
  ideal: i,
  warn: w,
  fail: f,
  margin: scanMargin(v, i, w, f),
);

/// The contrast check for a worst-case [ratio].
QrScanReason contrastReason(double ratio) => _reason(
  QrScanCheck.contrast,
  ratio,
  contrastIdeal,
  contrastWarn,
  contrastFail,
);

/// The module size check for [pixels] device pixels per module.
QrScanReason modulePixelsReason(double pixels) => _reason(
  QrScanCheck.modulePixels,
  pixels,
  modulePixelsIdeal,
  modulePixelsWarn,
  modulePixelsFail,
);
