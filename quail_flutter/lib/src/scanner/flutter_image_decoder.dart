import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:quail/quail.dart';

/// A `QrImageDecoder` on Flutter's image codecs: decodes [encoded] (PNG,
/// JPEG, WebP, GIF and what else the engine supports) to RGBA pixels.
Future<FrameView> decodeImageBytes(Uint8List encoded) async {
  final codec = await ui.instantiateImageCodec(encoded);
  final image = (await codec.getNextFrame()).image;
  final data = await image.toByteData();
  final frame = FrameView(
    pixels: data!.buffer.asUint8List(),
    width: image.width,
    height: image.height,
    format: QrPixelFormat.rgba8888,
  );
  image.dispose();
  codec.dispose();
  return frame;
}
