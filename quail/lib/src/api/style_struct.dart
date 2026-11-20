import 'dart:ffi';

import 'package:quail/src/api/eye_style.dart';
import 'package:quail/src/api/module_style.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/native/eye_style_struct.dart';
import 'package:quail/src/native/geometry_options_struct.dart';
import 'package:quail/src/native/module_style_struct.dart';

/// Fixed-point units per module (ADR 0006).
const int unitsPerModule = 1024;

int _units(double modules) => (modules * unitsPerModule).round();

void _module(ModuleStyleStruct out, ModuleStyle style) {
  out
    ..shape = style.shape.index
    ..scale = _units(style.scale)
    ..radius = _units(style.radius);
}

void _eye(EyeStyleStruct out, EyeStyle style) {
  out
    ..shape = style.shape.index
    ..mirror = style.mirror ? 1 : 0;
  final radii = style.radii.values;
  for (var i = 0; i < 4; i++) {
    out.radii[i] = _units(radii[i]);
  }
}

/// Writes [style] into the C `qr_geometry_options` at [out]; outline
/// points are allocated with [alloc].
void writeStyle(
  Pointer<GeometryOptionsStruct> out,
  QrStyle style,
  Allocator alloc,
) {
  final shape = style.silhouette;
  final points = alloc<Int32>(shape.points.length + 1);
  points.asTypedList(shape.points.length).setAll(0, shape.points);
  final o = out.ref
    ..structSize = sizeOf<GeometryOptionsStruct>()
    ..quietZone = style.quietZone
    ..timingAsData = style.timingAsData ? 1 : 0
    ..silhouette = shape.kind.index
    ..silhouetteParam = shape.param
    ..silhouettePoints = points
    ..silhouettePointCount = shape.points.length ~/ 2
    ..silhouetteFit = style.silhouetteFit.index
    ..outerPadding = style.outerPadding
    ..decorationSeed = style.decorationSeed & 0xFFFFFFFF;
  _module(o.data, style.data);
  _module(o.timing, style.timing);
  _eye(o.finderFrame, style.finderFrame);
  _eye(o.finderBall, style.finderBall);
  _eye(o.alignmentFrame, style.alignmentFrame);
  _eye(o.alignmentBall, style.alignmentBall);
}
