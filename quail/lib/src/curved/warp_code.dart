import 'dart:math';

import 'package:quail/src/curved/qr_warp.dart';
import 'package:quail/src/curved/qr_warped_code.dart';
import 'package:quail/src/maker/module_outline.dart';
import 'package:quail/src/reference/qr_code.dart';

/// [code] laid out for printing on the surface of [warp] so that it looks
/// square, [widthMm] wide, from the warp's eye (ADR 0070). Its outlines
/// are traced from the module outlines of `moduleOutlines`, with a point
/// every quarter module where the surface curves. The part of the
/// [quietZone] the eye cannot see is left out of the bounds. With
/// [prewarp] false the print is the plain square code, to compare.
///
/// Throws an [ArgumentError] when a dark module falls outside the part of
/// the surface the eye can see.
QrWarpedCode warpCode(
  QrCode code,
  QrWarp warp, {
  required double widthMm,
  int quietZone = 4,
  bool prewarp = true,
}) {
  final pitch = widthMm / code.size;
  final half = code.size / 2 + quietZone;
  (double, double)? place(double mx, double my) {
    final (u, v) = ((mx - half) * pitch, (my - half) * pitch);
    final p = prewarp ? warp.toPrint(u, v) : (x: u, y: v);
    return p == null ? null : (p.x, p.y);
  }

  List<(double, double)?> trace(List<(int, int)> loop, int perModule) => [
    for (var i = 0; i < loop.length; i++)
      for (final (a, b) in [(loop[i], loop[(i + 1) % loop.length])])
        for (
          var k = 0, n = max(1, perModule * (b.$1 - a.$1 + b.$2 - a.$2).abs());
          k < n;
          k++
        )
          place(a.$1 + (b.$1 - a.$1) * k / n, a.$2 + (b.$2 - a.$2) * k / n),
  ];
  final steps = prewarp && !warp.straight ? 4 : 1;
  final outlines = [
    for (final loop in moduleOutlines(code, quietZone: quietZone))
      [
        for (final p in trace(loop, steps))
          p ??
              (throw ArgumentError.value(widthMm, 'widthMm', 'is out of view')),
      ],
  ];
  final side = code.size + 2 * quietZone;
  final points = [
    for (final p in trace([(0, 0), (side, 0), (side, side), (0, side)], 4)) ?p,
    for (final loop in outlines) ...loop,
  ];
  final xs = [for (final p in points) p.$1];
  final ys = [for (final p in points) p.$2];
  final (left, top) = (xs.reduce(min), ys.reduce(min));
  return QrWarpedCode(
    code: code,
    warp: warp,
    widthMm: widthMm,
    quietZone: quietZone,
    prewarped: prewarp,
    outlines: outlines,
    bounds: (
      left: left,
      top: top,
      width: xs.reduce(max) - left,
      height: ys.reduce(max) - top,
    ),
  );
}
