import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:quail/quail.dart';

/// How a source's frames relate to its preview (ADR 0019): frames are
/// [imageWidth] by [imageHeight] as captured, the preview shows them
/// rotated clockwise by [rotation] and mirrored when [mirrored].
@immutable
final class PreviewGeometry {
  /// Creates a geometry.
  const factory({
    required int imageWidth,
    required int imageHeight,
    int rotation,
    bool mirrored,
  }) = PreviewGeometry._;

  const new _({
    required this.imageWidth,
    required this.imageHeight,
    this.rotation = 0,
    this.mirrored = false,
  });

  /// Frame width as captured.
  final int imageWidth;

  /// Frame height as captured.
  final int imageHeight;

  /// Clockwise rotation that makes the frame upright: 0, 90, 180 or 270.
  final int rotation;

  /// Whether the preview is mirrored (front cameras).
  final bool mirrored;

  /// The size of the upright preview.
  Size get upright => rotation % 180 == 0
      ? Size(imageWidth.toDouble(), imageHeight.toDouble())
      : Size(imageHeight.toDouble(), imageWidth.toDouble());

  /// The mapping for a view of [size] that shows the preview with [fit].
  QrViewport viewport(Size size, {QrFit fit = QrFit.cover}) => QrViewport(
    imageWidth: imageWidth,
    imageHeight: imageHeight,
    viewWidth: size.width,
    viewHeight: size.height,
    rotation: rotation,
    mirrored: mirrored,
    fit: fit,
  );

  @override
  bool operator ==(Object other) =>
      other is PreviewGeometry &&
      other.imageWidth == imageWidth &&
      other.imageHeight == imageHeight &&
      other.rotation == rotation &&
      other.mirrored == mirrored;

  @override
  int get hashCode => Object.hash(imageWidth, imageHeight, rotation, mirrored);
}
