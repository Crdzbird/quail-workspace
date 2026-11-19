/// Pixel layouts the reader accepts without conversion. Pass the Y plane
/// of a YUV frame as [gray8].
enum QrPixelFormat {
  /// One byte per pixel.
  gray8(1),

  /// Red, green, blue, alpha.
  rgba8888(4),

  /// Blue, green, red, alpha (iOS camera frames).
  bgra8888(4);

  new(this.bytesPerPixel);

  /// Bytes per pixel.
  final int bytesPerPixel;
}
