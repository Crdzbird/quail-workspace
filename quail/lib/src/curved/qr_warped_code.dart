import 'package:meta/meta.dart';
import 'package:quail/src/api/qr_raster.dart';
import 'package:quail/src/curved/qr_warp.dart';
import 'package:quail/src/curved/warp_raster.dart';
import 'package:quail/src/curved/warp_svg.dart';
import 'package:quail/src/curved/warp_view.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reference/qr_code.dart';

/// A code laid out for printing on a curved or angled surface (ADR 0070):
/// its dark outlines in print millimetres, and the print's bounds. Made by
/// `warpCode`.
@immutable
final class QrWarpedCode {
  /// Creates a warped code.
  const factory({
    required QrCode code,
    required QrWarp warp,
    required double widthMm,
    required int quietZone,
    required bool prewarped,
    required List<List<(double, double)>> outlines,
    required ({double left, double top, double width, double height}) bounds,
  }) = QrWarpedCode._;

  const new _({
    required this.code,
    required this.warp,
    required this.widthMm,
    required this.quietZone,
    required this.prewarped,
    required this.outlines,
    required this.bounds,
  });

  /// The symbol.
  final QrCode code;

  /// The surface and the eye it was laid out for.
  final QrWarp warp;

  /// Width of the symbol as the eye sees it, in millimetres.
  final double widthMm;

  /// Light margin in modules.
  final int quietZone;

  /// Whether the print is pre-warped; false for a plain square print.
  final bool prewarped;

  /// Closed outlines of the dark modules in print millimetres, outer ones
  /// clockwise and holes counter-clockwise, filled by the even-odd rule.
  final List<List<(double, double)>> outlines;

  /// The print with its quiet zone, in print millimetres.
  final ({double left, double top, double width, double height}) bounds;

  /// Whether print point ([x], [y]), in millimetres, is dark.
  bool darkAt(double x, double y) {
    final p = prewarped ? warp.toView(x, y) : (u: x, v: y);
    if (p == null) return false;
    final n = code.size;
    final mx = (p.u * n / widthMm + n / 2).floor();
    final my = (p.v * n / widthMm + n / 2).floor();
    return mx >= 0 && my >= 0 && mx < n && my < n && code.isDark(mx, my);
  }

  /// The print as an SVG document in millimetres, dark outlines filled
  /// by the even-odd rule, in the style of `outlineSvg`.
  String toSvg() => warpSvg(outlines, bounds);

  /// The print at [pixelsPerMm] as 8-bit gray (255 light), two by two
  /// samples a pixel.
  QrRaster rasterize(double pixelsPerMm) =>
      warpRaster(darkAt, bounds, pixelsPerMm);

  /// What a camera at the eye of [from] (this code's warp by default) sees
  /// of the print, [pixels] square, the symbol and its quiet zone filling
  /// four fifths of the frame. Read it with `decodeFrame` to check the
  /// print.
  FrameView cameraView({QrWarp? from, int pixels = 400}) => warpView(
    darkAt,
    from ?? warp,
    widthMm * (code.size + 2 * quietZone) / code.size * 1.25,
    pixels,
  );
}
