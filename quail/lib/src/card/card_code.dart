import 'dart:math';

import 'package:quail/src/api/module_style.dart';
import 'package:quail/src/api/qr_encoder.dart';
import 'package:quail/src/api/qr_geometry.dart';
import 'package:quail/src/api/qr_renderer.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/card/qr_card_cell.dart';
import 'package:quail/src/reference/encode_options.dart';

/// The geometry of [cell]'s code: version 1 at level M, so every cell has
/// 21 modules, its shape, and a quiet zone of 4 modules.
QrGeometry cardGeometry(QrCardCell cell) {
  final code = const QrEncoder(
    options: EncodeOptions(maxVersion: 1, boostEcc: false),
  ).encode(cell.payload);
  return QrRenderer(
    style: QrStyle(data: ModuleStyle(shape: cell.shape)),
  ).geometry(code);
}

/// The radius of a three-pass box blur close to a Gaussian of [sigma]
/// pixels: the passes add up to a variance of `r * (r + 1)`.
int boxRadius(double sigma) => ((sqrt(1 + 4 * sigma * sigma) - 1) / 2).round();
