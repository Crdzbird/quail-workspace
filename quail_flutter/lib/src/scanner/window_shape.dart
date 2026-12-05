import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show Matrix4;
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scene/layer_path.dart';

Path _rect(Rect bounds) => Path()..addRect(bounds);

Path _oval(Rect bounds) => Path()..addOval(bounds);

/// A squircle (ADR 0030) as 64 points: x and y follow the cube roots of
/// cos and sin.
Path _squircle(Rect b) => Path()
  ..addPolygon([
    for (final t in [for (var i = 0; i < 64; i++) i * pi / 32])
      b.center +
          Offset(
            b.width / 2 * cos(t).sign * pow(cos(t).abs(), 1 / 3),
            b.height / 2 * sin(t).sign * pow(sin(t).abs(), 1 / 3),
          ),
  ], true);

Path _fitInto(Path path, Rect bounds) {
  final from = path.getBounds();
  final sx = bounds.width / from.width;
  final sy = bounds.height / from.height;
  final m = Matrix4.identity()
    ..setEntry(0, 0, sx)
    ..setEntry(1, 1, sy)
    ..setEntry(0, 3, bounds.left - from.left * sx)
    ..setEntry(1, 3, bounds.top - from.top * sy);
  return path.transform(m.storage);
}

RRect _radii(Rect b, CornerRadii r) {
  final m = b.shortestSide / 7;
  return RRect.fromRectAndCorners(
    b,
    topLeft: Radius.circular(r.topLeft * m),
    topRight: Radius.circular(r.topRight * m),
    bottomRight: Radius.circular(r.bottomRight * m),
    bottomLeft: Radius.circular(r.bottomLeft * m),
  );
}

/// The outline of a scan window, built for the window's bounds (ADR 0020).
@immutable
final class WindowShape {
  /// A shape drawn by [build] inside the bounds it is given.
  const factory(Path Function(Rect bounds) build) = WindowShape._;

  /// A rectangle with corners of [radius].
  factory rounded(double radius) => WindowShape(
    (b) =>
        Path()..addRRect(RRect.fromRectAndRadius(b, Radius.circular(radius))),
  );

  /// The outline of a finder frame drawn with [eye], scaled to the
  /// bounds, so a scanner can match the codes an app draws.
  factory fromEye(EyeStyle eye) => WindowShape(
    (b) => switch (eye.shape) {
      EyeShape.diamond =>
        Path()..addPolygon([
          b.topCenter,
          b.centerRight,
          b.bottomCenter,
          b.centerLeft,
        ], true),
      EyeShape.rounded => Path()..addRRect(_radii(b, eye.radii)),
      EyeShape.circle || EyeShape.flower || EyeShape.petals => _oval(b),
      EyeShape.squircle => _squircle(b),
      EyeShape.square || EyeShape.asData || EyeShape.dotted => _rect(b),
    },
  );

  /// The outline of a generated code (ADR 0021), scaled to the window's
  /// bounds, so the window matches the codes an app draws; a rectangle
  /// for codes without an outline.
  factory fromOutline(QrGeometry geometry) => switch (geometry.outline) {
    final QrPathLayer outline => WindowShape(
      (b) => _fitInto(buildLayerPath(outline), b),
    ),
    null => rect,
  };

  const new _(this.build);

  /// A rectangle.
  static const WindowShape rect = WindowShape(_rect);

  /// An ellipse, a circle in square bounds.
  static const WindowShape oval = WindowShape(_oval);

  /// Builds the outline.
  final Path Function(Rect bounds) build;
}
