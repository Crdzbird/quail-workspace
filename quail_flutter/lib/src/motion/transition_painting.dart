import 'dart:ui';

import 'package:quail/quail.dart';
import 'package:quail_flutter/src/motion/paint_order.dart';
import 'package:quail_flutter/src/motion/scene_transition.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/widget/painter_parts.dart';

/// Paints [tr] at progress [t] into a box of [size] on a screen with
/// [devicePixelRatio], with the [logo] image if any (in [tint] when given).
/// In a reveal, layers other than data fade from the effect's floor.
void paintTransition(
  Canvas canvas,
  Size size,
  SceneTransition tr,
  double t,
  double devicePixelRatio,
  Image? logo, {
  Paint? tint,
}) {
  final area = Offset.zero & size;
  final old = tr.from;
  final to = tr.to;
  Offset scale(QuailScene s) =>
      Offset(size.width / s.width, size.height / s.height);
  double pixel(QuailScene s) => s.width / (size.width * devicePixelRatio);
  final fs = old == null ? Offset.zero : scale(old);
  final ts = scale(to);
  final floor = old == null ? tr.effect.floor : 0.0;
  final layerT = floor + (1 - floor) * t;
  for (final role in paintOrder) {
    final morph = role == LayerRole.data && tr.data.toField != null;
    if (morph) {
      tr.data.paint(canvas, area, fs, ts, t, (
        old == null ? 1 : pixel(old),
        pixel(to),
      ));
    }
    if (!morph) {
      final clip = role == LayerRole.decorationEdge ? to.outline : null;
      canvas.save();
      if (clip != null) {
        canvas
          ..scale(ts.dx, ts.dy)
          ..clipPath(clip)
          ..scale(1 / ts.dx, 1 / ts.dy);
      }
      tr.fades[role]?.paint(canvas, area, fs, ts, layerT);
      canvas.restore();
    }
    if (role == LayerRole.timing) {
      _logo(canvas, tr, fs, ts, layerT, logo, tint);
    }
  }
}

void _logo(
  Canvas canvas,
  SceneTransition tr,
  Offset fs,
  Offset ts,
  double t,
  Image? logo,
  Paint? tint,
) {
  final old = tr.from;
  final same = old != null && old.logoRect == tr.to.logoRect;
  if (old != null && !same) {
    canvas
      ..save()
      ..scale(fs.dx, fs.dy);
    paintLogo(canvas, old, logo, opacity: 1 - t, tint: tint);
    canvas.restore();
  }
  canvas
    ..save()
    ..scale(ts.dx, ts.dy);
  paintLogo(canvas, tr.to, logo, opacity: same ? 1 : t, tint: tint);
  canvas.restore();
}
