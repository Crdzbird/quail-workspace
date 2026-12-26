import 'dart:ui';

import 'package:quail/quail.dart';
import 'package:quail_flutter/src/motion/data_field.dart';
import 'package:quail_flutter/src/motion/fade_paint.dart';
import 'package:quail_flutter/src/motion/layer_fade.dart';
import 'package:quail_flutter/src/motion/module_field.dart';
import 'package:quail_flutter/src/motion/qr_module_effect.dart';
import 'package:quail_flutter/src/motion/scene_transition.dart';
import 'package:quail_flutter/src/motion/sdf_shape.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/scene/scene_key.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';

/// Plans a transition from [from] (null to reveal) to [to]: which modules
/// stay, which layers cross-fade and which paints they use (ADR 0016).
SceneTransition buildTransition({
  required QuailScene? from,
  required QuailScene to,
  required QuailBrushes fromBrushes,
  required QuailBrushes toBrushes,
  required QrModuleEffect effect,
}) {
  final sameVersion = from != null && from.code.version == to.code.version;
  bool sameStyle(LayerRole role) =>
      from != null &&
      layerStyleKey(from.style, role) == layerStyleKey(to.style, role);
  final a = sdfShape((from ?? to).style.data);
  final b = sdfShape(to.style.data);
  final shapeMode = a != null && b != null;
  final states = fieldStates(
    from == null ? null : drawnModules(from),
    drawnModules(to),
    share: sameVersion && (shapeMode || sameStyle(LayerRole.data)),
  );
  final fades = {
    for (final role in LayerRole.values)
      role: LayerFade(
        from: from?.layer(role),
        to: to.layer(role),
        fromPaint: from == null
            ? null
            : FadePaint(fromBrushes.fillOf(role), from.bounds),
        toPaint: FadePaint(
          toBrushes.fillOf(role),
          to.bounds,
          blendMode: BlendMode.plus,
        ),
        same:
            sameVersion &&
            role != LayerRole.data &&
            role != LayerRole.decoration &&
            role != LayerRole.decorationEdge &&
            sameStyle(role) &&
            fromBrushes.fillOf(role) == toBrushes.fillOf(role),
      ),
  };
  final oldBrush = fromBrushes.fillOf(LayerRole.data);
  final newBrush = toBrushes.fillOf(LayerRole.data);
  return SceneTransition(
    from: from,
    to: to,
    effect: effect,
    fades: fades,
    states: states,
    shapes: (a, b),
    data: DataField(
      shapeMode: shapeMode,
      fromPath: from?.layer(LayerRole.data),
      toPath: to.layer(LayerRole.data),
      toBounds: to.bounds,
      fill: oldBrush.toPaint(to.bounds)
        ..blendMode = shapeMode ? BlendMode.srcIn : BlendMode.srcOver,
      fromFill: oldBrush.toPaint(from?.bounds ?? to.bounds),
      recolor: oldBrush == newBrush
          ? null
          : FadePaint(newBrush, to.bounds, blendMode: BlendMode.srcATop),
    ),
  );
}
