import 'dart:math' as math;

import 'package:quail/quail.dart';

const double _unit = 1024;

/// A module shape as the field shader draws it: kind (0 box, 1 circle,
/// 2 diamond), half size and corner radius in units, and 1 in `bleed` when
/// the shape fills its cell and must merge with its neighbours.
typedef SdfShape = ({double kind, double half, double radius, double bleed});

/// The shader shape of a per-module [style], or null for merged shapes
/// (connected and liquid), which the shader can only mask.
SdfShape? sdfShape(ModuleStyle style) {
  final half = style.scale * _unit / 2;
  final full = style.scale >= 1 ? 1.0 : 0.0;
  return switch (style.shape) {
    ModuleShape.square => (kind: 0, half: half, radius: 0, bleed: full),
    ModuleShape.rounded => (
      kind: 0,
      half: half,
      radius: math.min(style.radius * _unit, half),
      bleed: 0,
    ),
    ModuleShape.circle => (kind: 1, half: half, radius: 0, bleed: 0),
    ModuleShape.diamond => (kind: 2, half: half, radius: 0, bleed: 0),
    ModuleShape.connected ||
    ModuleShape.liquid ||
    ModuleShape.barsHorizontal ||
    ModuleShape.barsVertical ||
    ModuleShape.chain ||
    ModuleShape.chainFull => null,
  };
}
