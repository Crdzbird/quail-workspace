import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:quail/quail.dart';
import 'package:quail_trust/src/copy_raster.dart';

/// A code with a copy detection patch (ADR 0079): the [code] at level H
/// with a centre square of [box] modules cleared through the logo solver
/// and filled with [pattern], fine noise cells seeded from a secret,
/// [cellsPerModule] across a module. Made by `copyProtect`.
@immutable
final class QrCopyCode {
  /// Creates a protected code.
  const factory({
    required QrCode code,
    required Uint8List hidden,
    required int box,
    required int cellsPerModule,
    required Uint8List pattern,
  }) = QrCopyCode._;

  const new _({
    required this.code,
    required this.hidden,
    required this.box,
    required this.cellsPerModule,
    required this.pattern,
  });

  /// The code, at level H.
  final QrCode code;

  /// The modules the logo solver cleared, one byte per module.
  final Uint8List hidden;

  /// Side of the patch in modules.
  final int box;

  /// Patch cells across one module.
  final int cellsPerModule;

  /// Patch cells row by row, [side] across, 1 dark.
  final Uint8List pattern;

  /// Patch cells across.
  int get side => box * cellsPerModule;

  /// First module of the patch, across and down.
  int get boxStart => (code.size - box) ~/ 2;

  /// The code at [pixelsPerCell] pixels per patch cell with a [quietZone]
  /// of modules, as 8-bit gray (255 light): print it at a size where a
  /// cell is one or a few printer dots.
  QrRaster rasterize(int pixelsPerCell, {int quietZone = 4}) =>
      copyRaster(this, pixelsPerCell, quietZone);
}
