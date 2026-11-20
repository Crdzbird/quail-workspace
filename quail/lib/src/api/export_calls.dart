import 'dart:convert';
import 'dart:typed_data';

import 'package:quail/src/api/layer_role.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/api/qr_background_shape.dart';
import 'package:quail/src/api/qr_color.dart';
import 'package:quail/src/api/qr_export_options.dart';
import 'package:quail/src/api/qr_raster.dart';
import 'package:quail/src/api/style_struct.dart';
import 'package:quail/src/core/core_arena.dart';
import 'package:quail/src/core/core_buffer.dart';
import 'package:quail/src/core/struct_ref.dart';
import 'package:quail/src/core/structs_export.dart';

void _color(StructRef out, QrColor c) => out
  ..setU8('r', c.r)
  ..setU8('g', c.g)
  ..setU8('b', c.b)
  ..setU8('a', c.a);

int _options(CoreArena arena, QrExportOptions o) {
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
    ..setI32('description_length', description.length);
  for (final role in LayerRole.values.take(8)) {
    _color(s.at('fills', role.index), o.fillOf(role));
  }
  _color(s.at('background'), o.background);
  return s.address;
}

Uint8List _export(
  Uint8List ir,
  QrExportOptions options,
  String name,
  int Function(CoreArena arena, int ir, int options, int out) call,
) => withCore((arena) {
  final out = arena.slot();
  checkStatus(
    call(arena, arena.bytes(ir), _options(arena, options), out),
    name,
  );
  return takeBuffer(arena.calls, arena.memory.getPointer(out));
});

/// Writes path IR [ir] as an SVG document.
String exportSvg(Uint8List ir, QrExportOptions options) => utf8.decode(
  _export(
    ir,
    options,
    'svg',
    (a, at, o, out) => a.calls.exportSvg(at, ir.length, o, out),
  ),
);

/// Writes path IR [ir] as a one-page PDF.
Uint8List exportPdf(Uint8List ir, QrExportOptions options) => _export(
  ir,
  options,
  'pdf',
  (a, at, o, out) => a.calls.exportPdf(at, ir.length, o, out),
);

/// Rasterizes path IR [ir] at [pixelsPerModule] (1 to 64).
QrRaster rasterize(Uint8List ir, int pixelsPerModule) => withCore((arena) {
  final out = arena.slot();
  final width = arena.alloc(4);
  final height = arena.alloc(4);
  final status = arena.calls.rasterize(
    arena.bytes(ir),
    ir.length,
    pixelsPerModule,
    width,
    height,
    out,
  );
  checkStatus(status, 'rasterize');
  return QrRaster(
    width: arena.memory.getI32(width),
    height: arena.memory.getI32(height),
    gray: takeBuffer(arena.calls, arena.memory.getPointer(out)),
  );
});
