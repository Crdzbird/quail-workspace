import 'dart:typed_data';

import 'package:quail/src/api/export_calls.dart' as calls;
import 'package:quail/src/api/path_ir_reader.dart';
import 'package:quail/src/api/qr_export_options.dart';
import 'package:quail/src/api/qr_path_layer.dart';
import 'package:quail/src/api/qr_raster.dart';

/// The vector geometry of a styled code, backed by its path IR (ADR 0006).
///
/// Coordinates are in units of 1/1024 module from the top-left corner of the
/// quiet zone. Painting reads [layers] without calling native code.
final class QrGeometry {
  /// Creates geometry from an already parsed path IR.
  const factory({
    required Uint8List ir,
    required int width,
    required int height,
    required List<QrPathLayer> layers,
    QrPathLayer? outline,
    ({int x, int y})? symbol,
  }) = QrGeometry._;

  const new _({
    required this.ir,
    required this.width,
    required this.height,
    required this.layers,
    this.outline,
    this.symbol,
  });

  /// The path IR bytes.
  final Uint8List ir;

  /// Width in units.
  final int width;

  /// Height in units.
  final int height;

  /// Filled layers in paint order.
  final List<QrPathLayer> layers;

  /// The silhouette outline, for backgrounds and scan windows; null for a
  /// square code without outer padding (ADR 0021).
  final QrPathLayer? outline;

  /// Top-left module of the symbol when it is not centred (ADR 0025,
  /// widest placement); null when it is centred.
  final ({int x, int y})? symbol;

  /// Top-left module of a symbol of [size] modules on this canvas.
  ({double x, double y}) symbolOrigin(int size) {
    final s = symbol;
    final centred = (widthModules - size) / 2;
    return s == null
        ? (x: centred, y: centred)
        : (x: s.x.toDouble(), y: s.y.toDouble());
  }

  /// Width in modules.
  double get widthModules => width / 1024;

  /// Height in modules.
  double get heightModules => height / 1024;

  /// Writes a self-contained SVG document (R7, R11, R12).
  String toSvg([QrExportOptions options = const QrExportOptions()]) =>
      calls.exportSvg(ir, options);

  /// Writes a one-page vector PDF.
  Uint8List toPdf([QrExportOptions options = const QrExportOptions()]) =>
      calls.exportPdf(ir, options);

  /// Renders 8-bit grayscale pixels at [pixelsPerModule] (1 to 64).
  QrRaster rasterize(int pixelsPerModule) =>
      calls.rasterize(ir, pixelsPerModule);
}

/// Reads path IR bytes produced by the core into a [QrGeometry].
///
/// Throws a [FormatException] when [ir] is not a version 1 path IR.
QrGeometry readGeometry(Uint8List ir) {
  final parsed = readPathIr(ir);
  return QrGeometry(
    ir: ir,
    width: parsed.width,
    height: parsed.height,
    layers: parsed.layers,
    outline: parsed.outline,
    symbol: parsed.symbol,
  );
}
