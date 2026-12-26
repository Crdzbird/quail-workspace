import 'package:quail/src/reader/qr_format.dart';
import 'package:quail/src/reader/qr_read_options.dart';

/// A copy of [o] with [formats] or [returnErrors] replaced.
QrReadOptions copyReadOptions(
  QrReadOptions o, {
  Set<QrFormat>? formats,
  bool? returnErrors,
}) => QrReadOptions(
  formats: formats ?? o.formats,
  tryHarder: o.tryHarder,
  tryRotate: o.tryRotate,
  tryInvert: o.tryInvert,
  tryDownscale: o.tryDownscale,
  isPure: o.isPure,
  returnErrors: returnErrors ?? o.returnErrors,
  binarizer: o.binarizer,
  downscaleThreshold: o.downscaleThreshold,
  downscaleFactor: o.downscaleFactor,
  maxSymbols: o.maxSymbols,
  secondChance: o.secondChance,
  hidden: o.hidden,
);
