import 'package:quail/src/api/eye_style.dart';
import 'package:quail/src/api/module_style.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/core/core_arena.dart';
import 'package:quail/src/core/struct_ref.dart';
import 'package:quail/src/core/structs_style.dart';

/// Fixed-point units per module (ADR 0006).
const int unitsPerModule = 1024;

int _units(double modules) => (modules * unitsPerModule).round();

void _module(StructRef out, ModuleStyle style) => out
  ..setI32('shape', style.shape.index)
  ..setI32('scale', _units(style.scale))
  ..setI32('radius', _units(style.radius));

void _eye(StructRef out, EyeStyle style) {
  out
    ..setI32('shape', style.shape.index)
    ..setI32('mirror', style.mirror ? 1 : 0);
  final radii = style.radii.values;
  for (var i = 0; i < 4; i++) {
    out.setI32('radii', _units(radii[i]), i);
  }
}

/// Allocates a C `qr_geometry_options` for [style] in [arena], outline
/// points included, and returns it.
StructRef writeStyle(CoreArena arena, QrStyle style) {
  final shape = style.silhouette;
  final points = arena.alloc(shape.points.length * 4 + 4);
  for (final (i, p) in shape.points.indexed) {
    arena.memory.setI32(points + i * 4, p);
  }
  final o = arena.struct(geometryOptionsStruct)
    ..setI32('quiet_zone', style.quietZone)
    ..setI32('timing_as_data', style.timingAsData ? 1 : 0)
    ..setI32('silhouette', shape.kind.index)
    ..setI32('silhouette_param', shape.param)
    ..setPointer('silhouette_points', points)
    ..setI32('silhouette_point_count', shape.points.length ~/ 2)
    ..setI32('silhouette_fit', style.silhouetteFit.index)
    ..setI32('outer_padding', style.outerPadding)
    ..setI32('silhouette_placement', shape.placement.index)
    ..setI32('decoration_seed', style.decorationSeed & 0xFFFFFFFF)
    ..setI32('decoration_pattern', style.decoration.index)
    ..setI32('ring_band', style.ringBand)
    ..setI32('palette_size', style.paletteSize)
    ..setI32('palette_seed', style.paletteSeed & 0xFFFFFFFF);
  final pattern = style.pattern;
  if (pattern != null) {
    o
      ..setI32('pattern_style', pattern.style.index + 1)
      ..setI32('pattern_pitch', (pattern.pitch * unitsPerModule).round())
      ..setI32('pattern_light', (pattern.light * 1000).round())
      ..setI32('pattern_dark', (pattern.dark * 1000).round())
      ..setI32('pattern_finders', pattern.patternedFinders ? 1 : 0);
  }
  _module(o.at('data'), style.data);
  _module(o.at('timing'), style.timing);
  _eye(o.at('finder_frame'), style.finderFrame);
  _eye(o.at('finder_ball'), style.finderBall);
  _eye(o.at('alignment_frame'), style.alignmentFrame);
  _eye(o.at('alignment_ball'), style.alignmentBall);
  return o;
}
