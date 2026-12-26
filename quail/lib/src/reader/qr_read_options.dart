import 'dart:typed_data';

import 'package:quail/src/api/keyed_value.dart';
import 'package:quail/src/reader/qr_binarizer.dart';
import 'package:quail/src/reader/qr_format.dart';
import 'package:quail/src/reader/qr_read_options_key.dart';

/// Settings of one reader pass, mapped onto zxing-cpp v3.2.2 (R15).
final class QrReadOptions with KeyedValue, QrReadOptionsValue {
  /// Creates options.
  const factory({
    Set<QrFormat> formats,
    bool tryHarder,
    bool tryRotate,
    bool tryInvert,
    bool tryDownscale,
    bool isPure,
    bool returnErrors,
    QrBinarizer binarizer,
    int downscaleThreshold,
    int downscaleFactor,
    int maxSymbols,
    bool secondChance,
    Uint8List? hiddenModules,
  }) = QrReadOptions._;

  const new _({
    this.formats = const {QrFormat.qrCode},
    this.tryHarder = true,
    this.tryRotate = true,
    this.tryInvert = true,
    this.tryDownscale = true,
    this.isPure = false,
    this.returnErrors = false,
    this.binarizer = QrBinarizer.localAverage,
    this.downscaleThreshold = 500,
    this.downscaleFactor = 3,
    this.maxSymbols = 1,
    this.secondChance = true,
    this.hiddenModules,
  });

  /// Formats to look for.
  final Set<QrFormat> formats;

  /// Spend more time looking.
  final bool tryHarder;

  /// Also try 90 degree rotations.
  final bool tryRotate;

  /// Also try light-on-dark images.
  final bool tryInvert;

  /// Also try downscaled copies of large images.
  final bool tryDownscale;

  /// The image is one clean, unrotated symbol (fastest).
  final bool isPure;

  /// Also return symbols that were found but not decoded.
  final bool returnErrors;

  /// The binarizer.
  final QrBinarizer binarizer;

  /// Downscale images whose larger side exceeds this (0 to 65535).
  final int downscaleThreshold;

  /// Downscale step (2 to 8).
  final int downscaleFactor;

  /// Most symbols per frame (1 to 16).
  final int maxSymbols;

  /// Run quail's second chance for styled codes when this pass decodes
  /// fewer than [maxSymbols] codes (ADR 0018).
  final bool secondChance;

  /// A style hint: one byte per module, non-zero where a logo hides it.
  final Uint8List? hiddenModules;

  /// A copy with [returnErrors] set, for adaptive escalation.
  QrReadOptions withErrors() => QrReadOptions(
    formats: formats,
    tryHarder: tryHarder,
    tryRotate: tryRotate,
    tryInvert: tryInvert,
    tryDownscale: tryDownscale,
    isPure: isPure,
    returnErrors: true,
    binarizer: binarizer,
    downscaleThreshold: downscaleThreshold,
    downscaleFactor: downscaleFactor,
    maxSymbols: maxSymbols,
    secondChance: secondChance,
    hiddenModules: hiddenModules,
  );
}
