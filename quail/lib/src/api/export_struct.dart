import 'dart:convert';
import 'dart:typed_data';

import 'package:quail/src/api/layer_role.dart';
import 'package:quail/src/api/qr_background_shape.dart';
import 'package:quail/src/api/qr_color.dart';
import 'package:quail/src/api/qr_export_options.dart';
import 'package:quail/src/api/style_struct.dart';
import 'package:quail/src/core/core_arena.dart';
import 'package:quail/src/core/struct_ref.dart';
import 'package:quail/src/core/structs_export.dart';

void _color(StructRef out, QrColor c) => out
  ..setU8('r', c.r)
  ..setU8('g', c.g)
  ..setU8('b', c.b)
  ..setU8('a', c.a);

/// Units of a turn in the core's angles.
const int _turn = 65536;

void _gradient(CoreArena arena, StructRef s, QrExportOptions o) {
  final g = o.gradient;
  if (g == null) {
    return;
  }
  final stops = g.stops;
  if (stops != null && stops.length != g.colors.length) {
    throw ArgumentError.value(stops, 'stops', 'needs one stop per colour');
  }
  s
    ..setI32(
      'gradient_roles',
      [
        for (final role in LayerRole.values.take(7))
          if (!o.fills.containsKey(role)) 1 << role.index,
      ].fold(0, (a, b) => a | b),
    )
    ..setI32('gradient_angle', (g.angle / 360 * _turn).round() % _turn)
    ..setPointer(
      'gradient_colors',
      arena.bytes([
        for (final c in g.colors) ...[c.r, c.g, c.b, c.a],
      ]),
    )
    ..setI32('gradient_length', g.colors.length);
  if (stops != null) {
    final words = Int32List.fromList([
      for (final t in stops) (t * _turn).round(),
    ]);
    s.setPointer('gradient_stops', arena.bytes(words.buffer.asUint8List()));
  }
}

/// Writes [o] as a `qr_export_options` struct in [arena]; its address.
int exportOptions(CoreArena arena, QrExportOptions o) {
  final title = utf8.encode(o.title);
  final description = utf8.encode(o.description);
  final s = arena.struct(exportOptionsStruct)
    ..setI32('background_radius', (o.backgroundRadius * unitsPerModule).round())
    ..setI32(
      'background_shape',
      o.backgroundShape == QrBackgroundShape.outline ? 0 : 1,
    )
    ..setI32('width_px', o.widthPx)
    ..setI32('module_points', o.modulePoints)
    ..setPointer('title', arena.bytes(title))
    ..setI32('title_length', title.length)
    ..setPointer('description', arena.bytes(description))
    ..setI32('description_length', description.length)
    ..setPointer(
      'palette',
      arena.bytes(
        Uint8List.fromList([
          for (final c in o.palette) ...[c.r, c.g, c.b, c.a],
        ]),
      ),
    )
    ..setI32('palette_length', o.palette.length);
  _gradient(arena, s, o);
  for (final role in LayerRole.values.take(8)) {
    _color(s.at('fills', role.index), o.fillOf(role));
  }
  _color(s.at('background'), o.background);
  return s.address;
}
