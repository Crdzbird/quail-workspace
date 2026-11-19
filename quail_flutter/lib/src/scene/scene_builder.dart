import 'dart:ui';

import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scene/layer_path.dart';
import 'package:quail_flutter/src/scene/logo_clip.dart';
import 'package:quail_flutter/src/scene/logo_fit.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';

const double _unit = 1024;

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
}) {
  final fit = fitLogo(data, encodeOptions, logo, autoRaiseEcc: autoRaiseEcc);
  final code = fit.code;
  final geometry = QrRenderer(style: style)
      .geometry(code, hidden: fit.solution?.hidden);
  final origin = (geometry.widthModules - code.size) / 2;
  final placed = fit.placed;
  final rect = placed == null
      ? null
      : Rect.fromCenter(
          center: Offset(
            (origin + (placed.centerX ?? code.size / 2)) * _unit,
            (origin + (placed.centerY ?? code.size / 2)) * _unit,
          ),
          width: placed.width * _unit,
          height: placed.height * _unit,
        );
  return QuailScene(
    code: code,
    width: geometry.width.toDouble(),
    height: geometry.height.toDouble(),
    layers: [for (final l in geometry.layers) (l.role, buildLayerPath(l))],
    logoRect: rect,
    logoClip: rect == null ? null : logoClipPath(code, placed!, rect, origin),
    logoVerdict: fit.verdict,
  );
}
