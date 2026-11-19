import 'dart:typed_data';

/// An 8-bit grayscale image rendered by the core: 255 light, 0 dark.
final class QrRaster {
  /// Creates a raster.
  const factory({
    required int width,
    required int height,
    required Uint8List gray,
  }) = QrRaster._;

  const new _({required this.width, required this.height, required this.gray});

  /// Width in pixels.
  final int width;

  /// Height in pixels.
  final int height;

  /// Pixels, row-major, `width * height` bytes.
  final Uint8List gray;
}
