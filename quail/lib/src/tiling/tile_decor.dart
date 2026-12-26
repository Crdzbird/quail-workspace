import 'dart:math';

/// Whether the point ([u], [v]) of a tile of side [tile], measured from
/// its top left, falls on the decoration of a band [gap] wide (ADR
/// 0091): a right triangle in each corner whose legs are 0.45 of the gap,
/// so four corners meeting make a diamond, and dots a quarter of the gap
/// across, two modules apart, on the middle line of each side's band.
bool inTileDecor(double u, double v, int tile, int gap) {
  final du = min(u, tile - u);
  final dv = min(v, tile - v);
  if (du + dv < 0.45 * gap) {
    return true;
  }
  final (along, across) = du < dv ? (v, du) : (u, dv);
  final first = gap / 2 + 0.5;
  final last = tile - gap / 2 - 0.5;
  if (along < first - 1 || along > last + 1) {
    return false;
  }
  final k = ((along - first) / 2).round();
  final centre = (first + 2 * k).clamp(first, last);
  return sqrt(pow(along - centre, 2) + pow(across - gap / 4, 2)) < gap / 8;
}

/// The centres of the dots [inTileDecor] draws on a tile of side [tile]
/// with a band [gap] wide, measured from its top left.
List<(double, double)> tileDots(int tile, int gap) {
  final first = gap / 2 + 0.5;
  final last = tile - gap / 2 - 0.5;
  final q = gap / 4;
  return [
    for (var t = first; t <= last + 1e-9; t += 2) ...[
      (q, t),
      (tile - q, t),
      (t, q),
      (t, tile - q),
    ],
  ];
}
