import 'package:meta/meta.dart';
import 'package:quail/src/api/outline_presets.dart';
import 'package:quail/src/api/regular_polygon.dart';
import 'package:quail/src/api/silhouette_kind.dart';
import 'package:quail/src/api/unit_points.dart';

/// The outer outline of a code (ADR 0021). Every outline but [square]
/// fills the band between the quiet zone and the outline with decoration
/// modules; the background can take the same shape.
@immutable
final class QrSilhouette {
  /// A square with corners rounded by [radius], from 0 (square) to 1 (half
  /// the side, a circle-like square).
  factory roundedSquare(double radius) => QrSilhouette._(
    SilhouetteKind.roundedSquare,
    param: (radius.clamp(0, 1) * 1000).round(),
  );

  /// A superellipse |x|^n + |y|^n = 1 with [exponent] 4, 6 or 8: rounder
  /// at 4, squarer at 8.
  factory squircle([int exponent = 4]) => switch (exponent) {
    4 || 6 || 8 => QrSilhouette._(SilhouetteKind.squircle, param: exponent),
    _ => throw ArgumentError.value(exponent, 'exponent', 'must be 4, 6 or 8'),
  };

  /// A regular polygon with [sides] (3 to 64), a vertex at the top turned
  /// clockwise by [rotation] radians, scaled to fill the unit square.
  factory polygon(int sides, {double rotation = 0}) =>
      QrSilhouette.custom(regularPolygon(sides, rotation), fit: true);

  /// Any closed outline through [points], 3 to 512 of them. With [fit] the
  /// points are scaled and centred into the unit square first; otherwise
  /// each must lie in it already (0 to 1). The outline must contain the
  /// centre of the square, or the code cannot be built.
  factory custom(List<(double, double)> points, {bool fit = false}) =>
      QrSilhouette._(SilhouetteKind.polygon, points: unitPoints(points, fit));

  const new _(this.kind, {this.param = 0, this.points = const []});

  /// The square symbol and quiet zone (no outline).
  static const QrSilhouette square = QrSilhouette._(SilhouetteKind.square);

  /// A circle.
  static const QrSilhouette circle = QrSilhouette._(SilhouetteKind.circle);

  /// A heart.
  static final QrSilhouette heart = QrSilhouette._(
    SilhouetteKind.polygon,
    points: heartOutline,
  );

  /// A five-pointed star.
  static final QrSilhouette star = QrSilhouette._(
    SilhouetteKind.polygon,
    points: starOutline,
  );

  /// A shield.
  static final QrSilhouette shield = QrSilhouette._(
    SilhouetteKind.polygon,
    points: shieldOutline,
  );

  /// A speech bubble with a tail at the bottom left.
  static final QrSilhouette speechBubble = QrSilhouette._(
    SilhouetteKind.polygon,
    points: speechBubbleOutline,
  );

  /// The kind.
  final SilhouetteKind kind;

  /// Corner radius in thousandths of half the side, or the exponent.
  final int param;

  /// Polygon vertices: x, y pairs, 0 to 65536.
  final List<int> points;

  @override
  bool operator ==(Object other) =>
      other is QrSilhouette &&
      other.kind == kind &&
      other.param == param &&
      _same(other.points, points);

  @override
  int get hashCode => Object.hash(kind, param, Object.hashAll(points));

  static bool _same(List<int> a, List<int> b) =>
      a.length == b.length &&
      Iterable<int>.generate(a.length).every((i) => a[i] == b[i]);
}
