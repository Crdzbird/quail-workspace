import 'package:quail/src/api/module_role.dart';
import 'package:quail/src/api/qr_roles.dart';
import 'package:quail/src/glyph/qr_glyph.dart';
import 'package:quail/src/reference/qr_code.dart';

/// A closed polygon of (x, y) points.
typedef GlyphPolygon = List<(double, double)>;

GlyphPolygon _square(double x, double y, double side) => [
  (x, y),
  (x + side, y),
  (x + side, y + side),
  (x, y + side),
];

Iterable<GlyphPolygon> _placed(QrGlyph g, double x, double y, double side) => g
    .polygons
    .map((p) => [for (final (u, v) in p) (x + u * side, y + v * side)]);

const Set<ModuleRole> _glyphRoles = {
  ModuleRole.data,
  ModuleRole.timing,
  ModuleRole.format,
  ModuleRole.version,
  ModuleRole.darkModule,
};

/// The dark parts of [code] drawn with [module] glyphs and [ball] finder
/// balls (ADR 0050), as polygons in modules with a [quietZone] margin,
/// filled by the even-odd rule. Finder frames and alignment patterns stay
/// square, as the safe envelope wants.
List<GlyphPolygon> glyphPolygons(
  QrCode code,
  QrGlyph module, {
  QrGlyph? ball,
  int quietZone = 4,
}) {
  final roles = moduleRoles(code.version);
  final n = code.size;
  final q = quietZone.toDouble();
  final out = <GlyphPolygon>[];
  for (final (fx, fy) in [(0, 0), (n - 7, 0), (0, n - 7)]) {
    final (x, y) = (fx + q, fy + q);
    out
      ..add(_square(x, y, 7))
      ..add(_square(x + 1, y + 1, 5))
      ..addAll(_placed(ball ?? QrGlyph([_square(0, 0, 1)]), x + 2, y + 2, 3));
  }
  for (var y = 0; y < n; y++) {
    for (var x = 0; x < n; x++) {
      final role = roles.roleAt(x, y);
      final dark = code.modules[y * n + x] == 1;
      if (dark && _glyphRoles.contains(role)) {
        out.addAll(_placed(module, x + q, y + q, 1));
      }
      if (dark && role == ModuleRole.alignmentFrame) {
        out.add(_square(x + q, y + q, 1));
      }
      if (role == ModuleRole.alignmentBall) {
        out.add(_square(x + q, y + q, 1));
      }
    }
  }
  return out;
}
