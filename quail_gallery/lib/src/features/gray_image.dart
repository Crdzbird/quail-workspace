import 'dart:typed_data';
import 'dart:ui' as ui;

/// A decoded image of 8-bit gray [pixels], [width] by [height].
Future<ui.Image> grayImage(Uint8List pixels, int width, int height) async {
  final rgba = Uint8List(width * height * 4);
  for (var i = 0; i < width * height; i++) {
    rgba
      ..fillRange(4 * i, 4 * i + 3, pixels[i])
      ..[4 * i + 3] = 255;
  }
  final buffer = await ui.ImmutableBuffer.fromUint8List(rgba);
  final descriptor = ui.ImageDescriptor.raw(
    buffer,
    width: width,
    height: height,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final codec = await descriptor.instantiateCodec();
  return (await codec.getNextFrame()).image;
}
