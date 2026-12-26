import 'dart:typed_data';

import 'package:quail/src/layers/layer_sample.dart';
import 'package:quail/src/reader/frame_decoder.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_pixel_format.dart';
import 'package:quail/src/reader/qr_read_pipeline.dart';
import 'package:quail/src/simulate/blur.dart';

Uint8List _gray(FrameView f) {
  if (f.format != QrPixelFormat.gray8) {
    return grayOf(f);
  }
  final out = Uint8List(f.width * f.height);
  for (var y = 0; y < f.height; y++) {
    out.setRange(y * f.width, (y + 1) * f.width, f.pixels, y * f.rowStride);
  }
  return out;
}

/// The text of stacked overlay shares in [photo] (ADR 0085), or null.
/// Light modules of a stack are half black in a fine checkerboard that
/// confuses binarizers when the camera resolves it, so the photo is read
/// as it is and then smoothed by box blurs of each of [radii] pixels.
String? readOverlay(
  FrameView photo, {
  List<int> radii = const [1, 2, 3, 4, 6, 8],
}) {
  final g = (px: _gray(photo), w: photo.width, h: photo.height);
  for (final r in [0, ...radii]) {
    final soft = blur(g, r);
    final read = decodeFrame(
      FrameView(pixels: soft.px, width: soft.w, height: soft.h),
      pipeline: QrReadPipeline.stillImage,
    ).results.firstOrNull;
    if (read?.text case final text?) {
      return text;
    }
  }
  return null;
}
