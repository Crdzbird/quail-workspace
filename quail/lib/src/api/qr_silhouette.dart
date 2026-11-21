import 'package:meta/meta.dart';
import 'package:quail/src/api/outline_presets.dart';
import 'package:quail/src/api/regular_polygon.dart';
import 'package:quail/src/api/silhouette_kind.dart';
import 'package:quail/src/api/silhouette_placement.dart';
import 'package:quail/src/api/unit_points.dart';

/// The outer outline of a code (ADR 0021, 0024, 0025): every outline but
/// [square] is filled with decoration modules around the code.
@immutable
final class QrSilhouette {
  /// A square with corners rounded by [radius], from 0 (square) to 1 (half
  /// the side, a circle-like square).
  factory roundedSquare(double radius) => QrSilhouette._(
    kind: SilhouetteKind.roundedSquare,
    param: (radius.clamp(0, 1) * 1000).round(),
  );

  /// A superellipse |x|^n + |y|^n = 1 with [exponent] 4, 6 or 8: rounder
  /// at 4, squarer at 8.
  factory squircle([int exponent = 4]) => QrSilhouette._(
    kind: SilhouetteKind.squircle,
    param: squircleExponent(exponent),
  );

  /// A regular polygon with [sides] (3 to 64), a vertex at the top turned
  /// clockwise by [rotation] radians, scaled to fill the unit square.
  factory polygon(int sides, {double rotation = 0}) =>
      QrSilhouette._(points: unitPoints(regularPolygon(sides, rotation), true));

  /// Any closed outline through [points] (3 to 512), scaled into the unit
  /// square with [fit], else within 0 to 1 already. The code goes to the
  /// outline's widest spot by default (ADR 0025), so any figure works.
  factory custom(
    List<(double, double)> points, {
    bool fit = false,
    SilhouettePlacement placement = SilhouettePlacement.widest,
  }) => QrSilhouette._(points: unitPoints(points, fit), placement: placement);

  const new _({
    this.kind = SilhouetteKind.polygon,
    this.param = 0,
    this.points = const [],
    this.placement = SilhouettePlacement.centre,
  });

  /// The square symbol and quiet zone (no outline).
  static const QrSilhouette square = QrSilhouette._(
    kind: SilhouetteKind.square,
  );

  /// A circle.
  static const QrSilhouette circle = QrSilhouette._(
    kind: SilhouetteKind.circle,
  );

  /// A heart.
  static final QrSilhouette heart = QrSilhouette._(points: heartOutline);

  /// A five-pointed star.
  static final QrSilhouette star = QrSilhouette._(points: starOutline);

  /// A shield.
  static final QrSilhouette shield = QrSilhouette._(points: shieldOutline);

  /// A speech bubble with a tail at the bottom left.
  static final QrSilhouette speechBubble = QrSilhouette._(
    points: speechBubbleOutline,
  );

  /// The kind.
  final SilhouetteKind kind;

  /// Corner radius in thousandths of half the side, or the exponent.
  final int param;

  /// Polygon vertices: x, y pairs, 0 to 65536.
  final List<int> points;

  /// Where the code sits inside the outline.
  final SilhouettePlacement placement;

  /// This outline with the code placed by [to].
  QrSilhouette withPlacement(SilhouettePlacement to) =>
      QrSilhouette._(kind: kind, param: param, points: points, placement: to);

  @override
  bool operator ==(Object other) =>
      other is QrSilhouette &&
      other.kind == kind &&
      other.param == param &&
      other.placement == placement &&
      sameInts(other.points, points);

  @override
  int get hashCode =>
      Object.hash(kind, param, placement, Object.hashAll(points));
}
