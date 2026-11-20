import 'dart:ui';

import 'package:quail/quail.dart';

/// Draws [path] of [role] with [paint]; the decoration edge of a seamless
/// silhouette (ADR 0024) is clipped to [outline] so the shape's edge is
/// smooth.
void drawLayer(
  Canvas canvas,
  LayerRole role,
  Path path,
  Paint paint,
  Path? outline,
) {
  if (role != LayerRole.decorationEdge || outline == null) {
    canvas.drawPath(path, paint);
    return;
  }
  canvas
    ..save()
    ..clipPath(outline)
    ..drawPath(path, paint)
    ..restore();
}
