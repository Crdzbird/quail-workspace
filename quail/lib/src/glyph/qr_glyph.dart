import 'dart:math';

import 'package:meta/meta.dart';
import 'package:quail/src/glyph/polygon_fill.dart';
import 'package:quail/src/glyph/qr_glyph_issue.dart';

/// A custom module or finder ball shape (ADR 0050): closed polygons in
/// the unit cell, (0, 0) top left to (1, 1) bottom right, filled by the
/// even-odd rule.
@immutable
final class QrGlyph {
  /// Creates a glyph from [polygons].
  const factory(List<List<(double, double)>> polygons) = QrGlyph._;

  const new _(this.polygons);

  /// A regular polygon of [sides] with corner radius [radius] around the
  /// centre, turned by [turn] radians.
  factory regular(int sides, {double radius = 0.5, double turn = 0}) =>
      QrGlyph([
        [
          for (var i = 0; i < sides; i++)
            (
              0.5 + radius * cos(turn + 2 * pi * i / sides),
              0.5 + radius * sin(turn + 2 * pi * i / sides),
            ),
        ],
      ]);

  /// A star of [points] tips between radii [inner] and [outer].
  factory star(int points, {double inner = 0.38, double outer = 0.5}) =>
      QrGlyph([
        [
          for (var i = 0; i < 2 * points; i++)
            (
              0.5 + (i.isEven ? outer : inner) * cos(-pi / 2 + pi * i / points),
              0.5 + (i.isEven ? outer : inner) * sin(-pi / 2 + pi * i / points),
            ),
        ],
      ]);

  /// The polygons.
  final List<List<(double, double)>> polygons;

  /// Share of the cell the glyph covers.
  double get area => coverage(polygons, 0, 0, 1, 1);

  /// Why this glyph may not scan as a data module; empty when it should.
  List<QrGlyphIssue> check() => [
    if (area < 0.5) QrGlyphIssue.tooThin,
    if (coverage(polygons, 1 / 3, 1 / 3, 2 / 3, 2 / 3) < 0.98)
      QrGlyphIssue.openCentre,
    if (polygons.any(
      (p) => p.any(
        (v) =>
            v.$1 < -1e-9 || v.$2 < -1e-9 || v.$1 > 1 + 1e-9 || v.$2 > 1 + 1e-9,
      ),
    ))
      QrGlyphIssue.outsideCell,
  ];

  @override
  bool operator ==(Object other) =>
      other is QrGlyph &&
      other.polygons.length == polygons.length &&
      Iterable<int>.generate(polygons.length)
          .every((i) => _same(other.polygons[i], polygons[i]));

  @override
  int get hashCode => Object.hashAll(polygons.expand((p) => p));
}

bool _same(List<(double, double)> a, List<(double, double)> b) =>
    a.length == b.length &&
    Iterable<int>.generate(a.length).every((i) => a[i] == b[i]);
