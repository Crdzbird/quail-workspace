import 'dart:typed_data';

import 'package:quail/src/reader/qr_pixel_format.dart';
import 'package:quail/src/reader/qr_rect.dart';

/// A frame to read: raw pixels plus their layout, with no conversion in
/// Dart (R13). The reader crops to [crop], then rotates clockwise by
/// [rotation] degrees; corners come back in this frame's pixels.
final class FrameView {
  /// Creates a view over [pixels].
  const factory({
    required Uint8List pixels,
    required int width,
    required int height,
    int? rowStride,
    QrPixelFormat format,
    int rotation,
    QrRect? crop,
    int frameId,
    Duration? timestamp,
  }) = FrameView._;

  const new _({
    required this.pixels,
    required this.width,
    required this.height,
    this._rowStride,
    this.format = QrPixelFormat.gray8,
    this.rotation = 0,
    this.crop,
    this.frameId = 0,
    this.timestamp,
  });

  /// The pixels, row after row.
  final Uint8List pixels;

  /// Width in pixels, 1 to 8192.
  final int width;

  /// Height in pixels, 1 to 8192.
  final int height;

  final int? _rowStride;

  /// Pixel layout.
  final QrPixelFormat format;

  /// Clockwise rotation to make the content upright: 0, 90, 180 or 270.
  final int rotation;

  /// Region to read, or null for the whole frame.
  final QrRect? crop;

  /// The caller's frame number, echoed in results.
  final int frameId;

  /// The caller's capture time, echoed in results.
  final Duration? timestamp;

  /// Bytes from one row to the next.
  int get rowStride => _rowStride ?? width * format.bytesPerPixel;

  /// The same layout without pixels, to send to the reader's worker.
  FrameView withoutPixels() => _copy(Uint8List(0), crop);

  /// The same frame read only inside [region] (null for the whole frame).
  FrameView withCrop(QrRect? region) => _copy(pixels, region);

  FrameView _copy(Uint8List bytes, QrRect? region) => FrameView(
    pixels: bytes,
    width: width,
    height: height,
    rowStride: rowStride,
    format: format,
    rotation: rotation,
    crop: region,
    frameId: frameId,
    timestamp: timestamp,
  );
}
