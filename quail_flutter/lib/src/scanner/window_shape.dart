import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:quail/quail.dart';

Path _rect(Rect bounds) => Path()..addRect(bounds);

Path _oval(Rect bounds) => Path()..addOval(bounds);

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
      EyeShape.circle => _oval(b),
      EyeShape.diamond =>
        Path()..addPolygon([
          b.topCenter,
          b.centerRight,
          b.bottomCenter,
          b.centerLeft,
        ], true),
      EyeShape.rounded => Path()..addRRect(_radii(b, eye.radii)),
      EyeShape.square || EyeShape.asData => _rect(b),
    },
  );

  const new _(this.build);

  /// A rectangle.
  static const WindowShape rect = WindowShape(_rect);

  /// An ellipse, a circle in square bounds.
  static const WindowShape oval = WindowShape(_oval);

  /// Builds the outline.
  final Path Function(Rect bounds) build;
}
