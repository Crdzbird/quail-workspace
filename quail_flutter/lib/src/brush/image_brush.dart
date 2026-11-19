import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:quail_flutter/src/brush/qr_brush.dart';

/// Fills a layer with an image scaled to cover the code's bounds.
final class ImageBrush implements QrBrush {
  /// Creates a brush from a decoded [image].
  const factory(Image image) = ImageBrush._;

  const new _(this.image);

  /// The image.
  final Image image;

  @override
  Paint toPaint(Rect bounds) {
    final scale = math.max(
      bounds.width / image.width,
      bounds.height / image.height,
    );
    final dx = bounds.left + (bounds.width - image.width * scale) / 2;
    final dy = bounds.top + (bounds.height - image.height * scale) / 2;
    final matrix = Float64List(16)
      ..[0] = scale
      ..[5] = scale
      ..[10] = 1
      ..[12] = dx
      ..[13] = dy
      ..[15] = 1;
    return Paint()
      ..shader = ImageShader(image, TileMode.clamp, TileMode.clamp, matrix);
  }

  @override
  List<Color> get colors => const [];
}
