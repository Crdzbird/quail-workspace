import 'dart:ui';

import 'package:quail/internal.dart';
import 'package:quail/quail.dart';

const double _unit = 1024;

/// The outline of [logo] at [rect] (units), minus the 5x5 area of every
/// alignment pattern of [code] that it overlaps, offset by [origin] modules
/// (the symbol's top-left module, ADR 0025).
Path logoClipPath(
  QrCode code,
  QrLogo logo,
  Rect rect,
  ({double x, double y}) origin,
) {
  final shape = Path();
  switch (logo.shape) {
    case LogoShape.rect:
      shape.addRect(rect);
    case LogoShape.roundedRect:
      shape.addRRect(
        RRect.fromRectAndRadius(
          rect,
          Radius.circular(logo.cornerRadius * _unit),
        ),
      );
    case LogoShape.circle:
      shape.addOval(
        Rect.fromCircle(center: rect.center, radius: rect.shortestSide / 2),
      );
  }
  final roles = moduleRoles(code.version);
  final keep = Path();
  for (var y = 0; y < code.size; y++) {
    for (var x = 0; x < code.size; x++) {
      if (roles.roleAt(x, y) != ModuleRole.alignmentBall) {
        continue;
      }
      final area = Rect.fromLTWH(
        (origin.x + x - 2) * _unit,
        (origin.y + y - 2) * _unit,
        5 * _unit,
        5 * _unit,
      );
      if (area.overlaps(rect)) {
        keep.addRect(area);
      }
    }
  }
  return Path.combine(PathOperation.difference, shape, keep);
}
