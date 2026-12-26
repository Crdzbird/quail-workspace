import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:quail/src/api/unit_points.dart';

/// Where a logo's artwork is visible (ADR 0031): [width] by [height] cells
/// laid over the logo's box, row-major, non-zero where the artwork shows.
/// With it, the solver excavates only the modules within the logo's
/// padding of what shows, so the code wraps the artwork instead of leaving
/// its whole box empty.
@immutable
final class LogoArtwork {
  /// Creates artwork cells; [width] and [height] run from 1 to 512 and
  /// [cells] holds `width * height` bytes.
  factory({required int width, required int height, required Uint8List cells}) {
    if (width < 1 || width > 512 || height < 1 || height > 512) {
      throw ArgumentError('artwork must be 1 to 512 cells a side');
    }
    if (cells.length != width * height) {
      throw ArgumentError.value(cells.length, 'cells', 'must be width*height');
    }
    return LogoArtwork._(width: width, height: height, cells: cells);
  }

  /// Cells from [rgba] pixels, [width] by [height]: visible where the alpha
  /// is at least [threshold] (0 to 255).
  factory fromRgba(
    Uint8List rgba, {
    required int width,
    required int height,
    int threshold = 24,
  }) => LogoArtwork(
    width: width,
    height: height,
    cells: Uint8List.fromList(
      List.generate(
        width * height,
        (i) => rgba[4 * i + 3] >= threshold ? 1 : 0,
      ),
    ),
  );

  const new _({required this.width, required this.height, required this.cells});

  /// Cells across.
  final int width;

  /// Cells down.
  final int height;

  /// One byte per cell, non-zero where the artwork shows.
  final Uint8List cells;

  @override
  bool operator ==(Object other) =>
      other is LogoArtwork &&
      other.width == width &&
      other.height == height &&
      sameInts(other.cells, cells);

  @override
  int get hashCode => Object.hash(width, height, Object.hashAll(cells));
}
