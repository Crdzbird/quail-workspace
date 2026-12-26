import 'dart:ui' as ui;

import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/gray_image.dart';

const String _text = 'https://pub.dev/packages/quail';

Future<ui.Image> _image(FrameView f) => grayImage(f.pixels, f.width, f.height);

String _verdict(FrameView f) =>
    decodeFrame(f).results.firstOrNull?.text == _text ? 'reads' : 'fails';

Future<List<(String, ui.Image)>> _pair(
  String name,
  QrWarp warp,
  QrCode code,
  double widthMm,
  double printPixelsPerMm,
  int pixels,
) async {
  final pre = warpCode(code, warp, widthMm: widthMm);
  final plain = warpCode(code, warp, widthMm: widthMm, prewarp: false);
  final r = pre.rasterize(printPixelsPerMm);
  final seenPlain = plain.cameraView(pixels: pixels);
  final seenPre = pre.cameraView(pixels: pixels);
  return [
    ('$name: the print', await grayImage(r.gray, r.width, r.height)),
    ('seen, plain: ${_verdict(seenPlain)}', await _image(seenPlain)),
    ('seen, pre-warped: ${_verdict(seenPre)}', await _image(seenPre)),
  ];
}

/// A label pre-warped for a 40 mm bottle and a floor code for a viewer at
/// 10 degrees, each printed and then seen by the simulated camera next to
/// the plain code under the same view.
Future<List<(String, ui.Image)>> curvedViews() async {
  final big = const QrEncoder(options: EncodeOptions(minVersion: 6))
      .encode(_text);
  final small = const QrEncoder().encode(_text);
  return [
    ...await _pair(
      '40 mm bottle',
      const QrCylinderWarp(diameterMm: 40, distanceMm: 250),
      big,
      30,
      6,
      240,
    ),
    ...await _pair(
      'floor, 10 degrees',
      const QrAngledWarp(heightMm: 1600, distanceMm: 9074),
      small,
      300,
      0.1,
      360,
    ),
  ];
}
