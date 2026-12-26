import 'dart:math';

import 'package:quail/src/picture/picture_cells.dart';
import 'package:quail/src/picture/picture_source.dart';
import 'package:quail/src/picture/qr_picture.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/simulate/blur.dart';

int _radius(double modules) {
  var r = 0;
  while (sqrt(3 * (pow(2 * r + 1, 2) - 1) / 12) / 9 < modules && r < 8) {
    r++;
  }
  return r;
}

bool _reads(QrPicture p, String text, double cameraBlur) {
  final r = p.rasterize(3);
  final sharp = (px: r.gray, w: r.width, h: r.width);
  return [sharp, blur(sharp, _radius(cameraBlur))].every(
    (g) =>
        decodeFrame(
          FrameView(pixels: g.px, width: g.w, height: g.h),
          pipeline: QrReadPipeline.stillImage,
        ).results.firstOrNull?.text ==
        text,
  );
}

/// [code] of [text] with [image] (gray or RGBA, any size, centre cropped)
/// drawn into its modules as a halftone (ADR 0064). Encode the code at
/// level H. Each module keeps its centre sub-cell, where scanners sample;
/// the result is read back, sharp and blurred by [cameraBlur] modules
/// (Gaussian spread) as a camera would see it, and when either fails the
/// module's cross, then the whole module, is kept instead.
/// [QrPicture.reads] says whether the final picture read.
QrPicture pictureCode(
  QrCode code,
  String text,
  FrameView image, {
  double cameraBlur = 0.15,
}) {
  final side = 3 * code.size;
  final tones = pictureTones(image, side);
  late QrPicture picture;
  for (var level = 0; level <= 2; level++) {
    final cells = pictureCells(code, tones, level);
    picture = QrPicture(
      side: side,
      cells: cells,
      protection: level,
      reads: false,
    );
    if (_reads(picture, text, cameraBlur)) {
      return QrPicture(
        side: side,
        cells: cells,
        protection: level,
        reads: true,
      );
    }
  }
  return picture;
}
