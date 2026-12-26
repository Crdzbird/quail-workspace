import 'dart:ui';

import 'package:quail/internal.dart';
import 'package:quail/quail.dart';

const double _unit = 1024;

/// Rectangles in units of the alignment patterns of [code] that [rect]
/// overlaps, which the logo leaves visible; [origin] is the symbol's
/// top-left module.
List<Rect> logoKeepOut(QrCode code, Rect rect, ({double x, double y}) origin) {
  final roles = moduleRoles(code.version);
  return [
    for (var y = 0; y < code.size; y++)
      for (var x = 0; x < code.size; x++)
        if (roles.roleAt(x, y) == ModuleRole.alignmentBall)
          Rect.fromLTWH(
            (origin.x + x - 2) * _unit,
            (origin.y + y - 2) * _unit,
            5 * _unit,
            5 * _unit,
          ),
  ].where((a) => a.overlaps(rect)).toList();
}

/// The SVG shape of a logo of [shape] at [rect], filled white for a mask.
String logoShapeSvg(
  LogoShape shape,
  Rect rect,
  double cornerRadius,
) => switch (shape) {
  LogoShape.rect =>
    '<rect x="${rect.left}" y="${rect.top}" width="${rect.width}" '
        'height="${rect.height}" fill="#fff"/>',
  LogoShape.roundedRect =>
    '<rect x="${rect.left}" y="${rect.top}" width="${rect.width}" '
        'height="${rect.height}" rx="${cornerRadius * _unit}" fill="#fff"/>',
  LogoShape.circle =>
    '<circle cx="${rect.center.dx}" cy="${rect.center.dy}" '
        'r="${rect.shortestSide / 2}" fill="#fff"/>',
};
