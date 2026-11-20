import 'dart:math' as math;
import 'dart:ui';

import 'package:quail/quail.dart';

/// The frame region behind [window] (view coordinates of [viewport]): the
/// axis-aligned bounds of its four corners in image pixels, clamped to
/// the image; null when nothing of the image is inside.
QrRect? windowCrop(Rect window, QrViewport viewport) {
  final corners = [
    viewport.toImage(window.left, window.top),
    viewport.toImage(window.right, window.top),
    viewport.toImage(window.right, window.bottom),
    viewport.toImage(window.left, window.bottom),
  ];
  final left = math.max(0, corners.map((p) => p.x).reduce(math.min).floor());
  final top = math.max(0, corners.map((p) => p.y).reduce(math.min).floor());
  final right = math.min(
    viewport.imageWidth,
    corners.map((p) => p.x).reduce(math.max).ceil(),
  );
  final bottom = math.min(
    viewport.imageHeight,
    corners.map((p) => p.y).reduce(math.max).ceil(),
  );
  if (right - left < 1 || bottom - top < 1) {
    return null;
  }
  return QrRect(left, top, right - left, bottom - top);
}
