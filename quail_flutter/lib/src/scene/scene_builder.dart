import 'dart:ui';

import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scene/layer_path.dart';
import 'package:quail_flutter/src/scene/logo_clip.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/scene/run_off.dart';
import 'package:quail_flutter/src/scene/scene_plan.dart';

const double _unit = 1024;

/// UTF-8 payload size from which `QuailCode` builds scenes in a background
/// isolate (measured in `benchmarks/flutter-m5.md`).
const int backgroundBuildBytes = 256;

/// Encodes [data], fits [logo] (raising the error correction level when
/// [autoRaiseEcc], else shrinking it) and builds the paths of a scene.
///
/// Throws an `EncodeException` when the payload does not fit.
QuailScene buildScene({
  required String data,
  EncodeOptions encodeOptions = const EncodeOptions(),
  QrStyle style = const QrStyle(),
  QrLogo? logo,
  bool autoRaiseEcc = true,
}) => sceneFromPlan(
  planScene(
    data: data,
    encodeOptions: encodeOptions,
    style: style,
    logo: logo,
    autoRaiseEcc: autoRaiseEcc,
  ),
  style,
);

/// Like [buildScene], but encodes and builds the geometry in a background
/// isolate (inline on the web); only the paths are created on the calling
/// isolate.
Future<QuailScene> buildSceneInBackground({
  required String data,
  EncodeOptions encodeOptions = const EncodeOptions(),
  QrStyle style = const QrStyle(),
  QrLogo? logo,
  bool autoRaiseEcc = true,
}) async {
  final plan = await runOff(
    () => planScene(
      data: data,
      encodeOptions: encodeOptions,
      style: style,
      logo: logo,
      autoRaiseEcc: autoRaiseEcc,
    ),
  );
  return sceneFromPlan(plan, style);
}

/// Creates the paths of a scene from a [plan] built with [style].
QuailScene sceneFromPlan(ScenePlan plan, QrStyle style) {
  final (:fit, :geometry) = plan;
  final code = fit.code;
  final origin = geometry.symbolOrigin(code.size);
  final placed = fit.placed;
  final rect = placed == null
      ? null
      : Rect.fromCenter(
          center: Offset(
            (origin.x + (placed.centerX ?? code.size / 2)) * _unit,
            (origin.y + (placed.centerY ?? code.size / 2)) * _unit,
          ),
          width: placed.width * _unit,
          height: placed.height * _unit,
        );
  return QuailScene(
    code: code,
    style: style,
    width: geometry.width.toDouble(),
    height: geometry.height.toDouble(),
    gridOrigin: Offset(origin.x * _unit, origin.y * _unit),
    layers: [for (final l in geometry.layers) (l.role, buildLayerPath(l))],
    slots: [for (final l in geometry.layers) buildSlotPaths(l)],
    outline: switch (geometry.outline) {
      final QrPathLayer o => buildLayerPath(o),
      null => null,
    },
    hidden: fit.solution?.hidden,
    logoRect: rect,
    logoClip: rect == null ? null : logoClipPath(code, placed!, rect, origin),
    logoVerdict: fit.verdict,
  );
}
