import 'dart:typed_data';

import 'package:quail/src/api/eye_shape.dart';
import 'package:quail/src/api/eye_style.dart';
import 'package:quail/src/api/layer_role.dart';
import 'package:quail/src/api/module_shape.dart';
import 'package:quail/src/api/module_style.dart';
import 'package:quail/src/api/qr_geometry.dart';
import 'package:quail/src/api/qr_path_layer.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/api/silhouette_kind.dart';
import 'package:quail/src/reference/qr_code.dart';

bool _square(ModuleStyle m) => m.shape == ModuleShape.square && m.scale >= 1;

bool _eye(EyeStyle e) => e.shape == EyeShape.square;

/// Whether [style] draws nothing but full square modules, so the pure-Dart
/// fallback can draw it without the core (ADR 0023).
bool isPlainStyle(QrStyle style) =>
    _square(style.data) &&
    (style.timingAsData || _square(style.timing)) &&
    _eye(style.finderFrame) &&
    _eye(style.finderBall) &&
    _eye(style.alignmentFrame) &&
    _eye(style.alignmentBall) &&
    style.silhouette.kind == SilhouetteKind.square &&
    style.outerPadding == 0;

/// Square modules of [code] with a quiet zone of [quietZone] modules, built
/// in Dart for the web when the core cannot load. One data layer and no
/// path IR, so exports still need the core.
QrGeometry plainGeometry(QrCode code, int quietZone) {
  const unit = 1024;
  final verbs = <int>[];
  final points = <int>[];
  for (var y = 0; y < code.size; y++) {
    for (var x = 0; x < code.size; x++) {
      if (code.modules[y * code.size + x] != 0) {
        final left = (x + quietZone) * unit;
        final top = (y + quietZone) * unit;
        verbs.addAll([0, 1, 1, 1, 4]);
        points.addAll([
          left,
          top,
          left + unit,
          top,
          left + unit,
          top + unit,
          left,
          top + unit,
        ]);
      }
    }
  }
  final side = (code.size + 2 * quietZone) * unit;
  return QrGeometry(
    ir: Uint8List(0),
    width: side,
    height: side,
    layers: [
      QrPathLayer(
        role: LayerRole.data,
        verbs: Uint8List.fromList(verbs),
        points: Int32List.fromList(points),
        groups: Uint16List(verbs.length ~/ 5),
      ),
    ],
  );
}
