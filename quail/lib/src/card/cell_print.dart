import 'dart:typed_data';

import 'package:quail/src/card/card_code.dart';
import 'package:quail/src/card/qr_card_cell.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/simulate/blur.dart';
import 'package:quail/src/simulate/gray.dart';
import 'package:quail/src/simulate/resample.dart';

const int _ppm = 16;

/// [cell]'s code as printed, [pxPerMm] pixels per millimetre (at most
/// `16 / moduleMm`), quiet zone included: rendered, faded to its contrast
/// and blurred by its printed blur.
Gray printCell(QrCardCell cell, {double pxPerMm = 20}) {
  final r = cardGeometry(cell).rasterize(_ppm);
  final faded = Uint8List(r.gray.length);
  for (var i = 0; i < faded.length; i++) {
    faded[i] = clampByte(255 - (255 - r.gray[i]) * cell.contrast);
  }
  final sized = shrink((
    px: faded,
    w: r.width,
    h: r.height,
  ), cell.moduleMm * pxPerMm / _ppm);
  return blur(sized, boxRadius(cell.blurMm * pxPerMm));
}

/// [cell]'s code as printed (ADR 0083), as a frame of [pxPerMm] pixels
/// per millimetre, quiet zone included.
FrameView cardCellPrint(QrCardCell cell, {double pxPerMm = 20}) {
  final g = printCell(cell, pxPerMm: pxPerMm);
  return FrameView(pixels: g.px, width: g.w, height: g.h);
}
