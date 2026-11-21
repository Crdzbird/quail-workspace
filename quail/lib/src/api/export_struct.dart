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
  for (final role in LayerRole.values.take(8)) {
    _color(s.at('fills', role.index), o.fillOf(role));
  }
  _color(s.at('background'), o.background);
  return s.address;
}
