import 'dart:math';

import 'package:quail/src/analyzer/qr_print_check.dart';
import 'package:quail/src/placement/busy_map.dart';
import 'package:quail/src/placement/qr_placement.dart';
import 'package:quail/src/reader/frame_view.dart';

/// Finds the calmest, brightest square on [picture] for a code of
/// [modules] (quiet zone included) (ADR 0053). The square is at least
/// [minShare] of the short side, or, with the poster's printed
/// [posterWidth] and a scanning [distance] in millimetres, at least what
/// [check] needs, even past [maxShare]; it grows while it stays calm, up
/// to [maxShare].
QrPlacement placeCode(
  FrameView picture, {
  required double modules,
  double minShare = 0.15,
  double maxShare = 0.4,
  double? posterWidth,
  double distance = 300,
  QrPrintCheck check = const QrPrintCheck(),
}) {
  final map = busyMap(picture);
  final short = min(picture.width, picture.height).toDouble();
  final printed = posterWidth == null
      ? 0.0
      : check.minimumWidth(modules, distance: distance) /
            posterWidth *
            picture.width;
  final minimum = max(minShare * short, printed);
  final shortMap = min(map.w, map.h);
  final side = min(shortMap, max(4, (minimum / map.scale).ceil()));
  (double, int, int, int) search(int s) {
    final step = max(1, s ~/ 8);
    var found = (double.infinity, 0, 0, s);
    for (var y = 0; y + s <= map.h; y += step) {
      for (var x = 0; x + s <= map.w; x += step) {
        final busy = squareMean(map.edges, map.w, x, y, s);
        final dark = 1 - squareMean(map.luma, map.w, x, y, s);
        final score = busy + 0.25 * dark;
        if (score < found.$1) {
          found = (score, x, y, s);
        }
      }
    }
    return found;
  }

  var best = search(side);
  final largest = min(shortMap, (maxShare * short / map.scale).floor());

  for (var s = (side * 1.15).ceil(); s <= largest; s = (s * 1.15).ceil()) {
    final next = search(s);
    if (next.$1 > best.$1 * 1.1 + 0.002) {
      break;
    }
    best = next;
  }
  final (_, x, y, s) = best;
  return QrPlacement(
    left: x * map.scale,
    top: y * map.scale,
    side: s * map.scale,
    busyness: squareMean(map.edges, map.w, x, y, s),
    brightness: squareMean(map.luma, map.w, x, y, s),
    minimumSide: minimum,
  );
}
