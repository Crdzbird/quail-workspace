import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:quail/src/api/layer_role.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/api/qr_background_shape.dart';
import 'package:quail/src/api/qr_color.dart';
import 'package:quail/src/api/qr_export_options.dart';
import 'package:quail/src/api/qr_raster.dart';
import 'package:quail/src/api/style_struct.dart';
import 'package:quail/src/native/export_native.dart';
import 'package:quail/src/native/export_options_struct.dart';
import 'package:quail/src/native/native_buffer.dart';
import 'package:quail/src/native/rgba_struct.dart';

void _color(RgbaStruct out, QrColor c) => out
  ..r = c.r
  ..g = c.g
  ..b = c.b
  ..a = c.a;

Pointer<ExportOptionsStruct> _options(Arena arena, QrExportOptions o) {
  final title = utf8.encode(o.title);
  final description = utf8.encode(o.description);
  final titlePtr = arena<Uint8>(title.length + 1);
  final descriptionPtr = arena<Uint8>(description.length + 1);
  titlePtr.asTypedList(title.length).setAll(0, title);
  descriptionPtr.asTypedList(description.length).setAll(0, description);
  final out = arena<ExportOptionsStruct>();
  final s = out.ref
    ..structSize = sizeOf<ExportOptionsStruct>()
    ..backgroundRadius = (o.backgroundRadius * unitsPerModule).round()
    ..backgroundShape = o.backgroundShape == QrBackgroundShape.outline ? 0 : 1
    ..widthPx = o.widthPx
    ..modulePoints = o.modulePoints
    ..title = titlePtr.cast()
    ..titleLength = title.length
    ..description = descriptionPtr.cast()
    ..descriptionLength = description.length;
  for (final role in LayerRole.values) {
    _color(s.fills[role.index], o.fillOf(role));
  }
  _color(s.background, o.background);
  return out;
}

/// Writes path IR [ir] as an SVG document.
String exportSvg(Uint8List ir, QrExportOptions options) => using((arena) {
  ensureAbi();
  final out = arena<Pointer<Void>>();
  final status = qrExportSvg(
    ir.address,
    ir.length,
    _options(arena, options),
    out,
  );
  checkStatus(status, 'svg');
  return utf8.decode(copyBuffer(out.value));
});

/// Writes path IR [ir] as a one-page PDF.
Uint8List exportPdf(Uint8List ir, QrExportOptions options) => using((arena) {
  ensureAbi();
  final out = arena<Pointer<Void>>();
  final status = qrExportPdf(
    ir.address,
    ir.length,
    _options(arena, options),
    out,
  );
  checkStatus(status, 'pdf');
  return copyBuffer(out.value);
});

/// Rasterizes path IR [ir] at [pixelsPerModule] (1 to 64).
QrRaster rasterize(Uint8List ir, int pixelsPerModule) => using((arena) {
  ensureAbi();
  final out = arena<Pointer<Void>>();
  final width = arena<Int32>();
  final height = arena<Int32>();
  final status = qrRasterize(
    ir.address,
    ir.length,
    pixelsPerModule,
    width,
    height,
    out,
  );
  checkStatus(status, 'rasterize');
  return QrRaster(
    width: width.value,
    height: height.value,
    gray: copyBuffer(out.value),
  );
});
