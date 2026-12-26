import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/gray_image.dart';
import 'package:quail_gallery/src/features/image_strip.dart';

const String _text = 'https://pub.dev/packages/quail';

String _reads(Uint8List gray, int side) {
  final read = readOverlay(FrameView(pixels: gray, width: side, height: side));
  return read == null ? 'nothing reads' : 'reads $read';
}

/// The two overlay shares of a code, each noise alone, then stacked in
/// register and half a subpixel off, captioned with what quail reads.
Future<List<(String, ui.Image)>> overlayViews() async {
  final overlay = overlayCode(const QrEncoder().encode(_text));
  final first = overlay.rasterize(1, scale: 2);
  final second = overlay.rasterize(2, scale: 2);
  final stacked = overlay.stack(scale: 2);
  final off = overlay.stack(scale: 2, dx: 1);
  final w = first.width;
  return await [
    ('share 1: ${_reads(first.gray, w)}', first.gray),
    ('share 2: ${_reads(second.gray, w)}', second.gray),
    ('stacked: ${_reads(stacked.gray, w)}', stacked.gray),
    ('half a subpixel off: ${_reads(off.gray, w)}', off.gray),
  ].map((e) async => (e.$1, await grayImage(e.$2, w, w))).wait;
}

/// The overlay demo: four captioned images side by side.
Widget overlayDemo() => imageStrip(overlayViews(), height: 180);
