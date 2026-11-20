import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:quail_flutter/src/scanner/scan_placement.dart';
import 'package:quail_flutter/src/scanner/window_shape.dart';

/// The part of the preview that is read (ADR 0020): only pixels inside
/// its bounds reach the reader, and with a non-rectangular [shape] codes
/// whose centre lies outside the shape are dropped.
@immutable
final class ScanWindow {
  /// Creates a window. [extent] is the share of the view's shorter side
  /// the window's longer side takes, [aspect] its width over its height;
  /// [rect] is used by [ScanPlacement.fixed].
  const factory({
    WindowShape shape,
    ScanPlacement placement,
    double extent,
    double aspect,
    Rect? rect,
    double margin,
  }) = ScanWindow._;

  const new _({
    this.shape = WindowShape.rect,
    this.placement = ScanPlacement.centered,
    this.extent = 0.7,
    this.aspect = 1,
    this.rect,
    this.margin = 0,
  });

  /// The whole view, as a rectangle.
  static const ScanWindow full = ScanWindow(extent: 0);

  /// The outline.
  final WindowShape shape;

  /// Where it sits.
  final ScanPlacement placement;

  /// Share of the view's shorter side; 0 means the whole view.
  final double extent;

  /// Width over height.
  final double aspect;

  /// The bounds for [ScanPlacement.fixed].
  final Rect? rect;

  /// View pixels read beyond the drawn window on every side (ADR 0021), so
  /// a code touching its edge still decodes.
  final double margin;

  /// The window's starting bounds in a view of [size].
  Rect boundsIn(Size size) {
    final fixed = rect;
    if (placement == ScanPlacement.fixed && fixed != null) {
      return fixed;
    }
    if (extent <= 0) {
      return Offset.zero & size;
    }
    final side = math.min(size.width, size.height) * extent;
    final w = aspect >= 1 ? side : side * aspect;
    final h = aspect >= 1 ? side / aspect : side;
    return Rect.fromCenter(
      center: size.center(Offset.zero),
      width: w,
      height: h,
    );
  }
}
