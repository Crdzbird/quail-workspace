import 'dart:convert';
import 'dart:typed_data';

import 'package:quail/src/api/export_struct.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/api/qr_export_options.dart';
import 'package:quail/src/api/qr_raster.dart';
import 'package:quail/src/core/core_arena.dart';
import 'package:quail/src/core/core_buffer.dart';

Uint8List _export(
  Uint8List ir,
  QrExportOptions options,
  String name,
  int Function(CoreArena arena, int ir, int options, int out) call,
) => withCore((arena) {
  final out = arena.slot();
  checkStatus(
    call(arena, arena.bytes(ir), exportOptions(arena, options), out),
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
