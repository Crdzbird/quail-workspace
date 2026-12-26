import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:quail/quail.dart';

/// Where [image] shows when it is drawn contained in a logo box [aspect]
/// times as tall as wide, measured on a grid [across] cells wide
/// (ADR 0031). The grid matches how the logo is painted.
Future<LogoArtwork> artworkCells(
  ui.Image image, {
  required double aspect,
  int across = 96,
}) async {
  final down = math.max(1, math.min(512, (across * aspect).round()));
  final recorder = ui.PictureRecorder();
  paintImage(
    canvas: Canvas(recorder),
    rect: Rect.fromLTWH(0, 0, across.toDouble(), down.toDouble()),
    image: image,
    fit: BoxFit.contain,
  );
  final picture = recorder.endRecording();
  final small = await picture.toImage(across, down);
  picture.dispose();
  final bytes = await small.toByteData();
  small.dispose();
  return LogoArtwork.fromRgba(
    bytes!.buffer.asUint8List(),
    width: across,
    height: down,
  );
}

/// The height of [logo]'s box as a share of its width.
double logoAspect(QrLogo logo) =>
    logo.share == null ? logo.height / logo.width : logo.height;
