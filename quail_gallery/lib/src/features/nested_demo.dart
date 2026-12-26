import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/gray_image.dart';
import 'package:quail_gallery/src/features/image_strip.dart';

const String _far = 'https://pub.dev/packages/quail';
const String _near = 'https://pub.dev/packages/quail_flutter';

String _reads(Uint8List gray, int side) {
  final texts = decodeFrame(
    FrameView(pixels: gray, width: side, height: side),
    pipeline: QrReadPipeline.stillImage,
  ).results.map((r) => r.text).toSet();
  return [
    if (texts.contains(_far)) 'quail',
    if (texts.contains(_near)) 'quail_flutter',
  ].join(' and ');
}

/// The nested code seen small, as from far away, and its centre seen up
/// close, each captioned with what quail's reader found there.
Future<List<(String, ui.Image)>> nestedViews() async {
  final code = nestCodes(_far, _near);
  final far = code.rasterize(3);
  final near = code.rasterize(16);
  final left = (4 + code.boxStart - 1) * 16;
  final side = (code.box + 2) * 16;
  final crop = Uint8List(side * side);
  for (var y = 0; y < side; y++) {
    crop.setRange(
      y * side,
      (y + 1) * side,
      near.gray,
      (left + y) * near.width + left,
    );
  }
  return [
    (
      'far: ${_reads(far.gray, far.width)}',
      await grayImage(far.gray, far.width, far.height),
    ),
    ('close: ${_reads(crop, side)}', await grayImage(crop, side, side)),
  ];
}

/// A nested code widget next to what reads from far away and up close.
Widget nestedDemo() => Wrap(
  spacing: 16,
  runSpacing: 16,
  children: [
    const SizedBox.square(
      dimension: 160,
      child: QuailNestedCode(outer: _far, inner: _near),
    ),
    imageStrip(nestedViews(), height: 140),
  ],
);
