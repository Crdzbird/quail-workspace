import 'package:meta/meta.dart';
import 'package:quail/src/geometry/qr_fit.dart';
import 'package:quail/src/geometry/viewport_math.dart';
import 'package:quail/src/reader/qr_point.dart';

/// Maps between camera image pixels and view coordinates (R17): the image
/// is rotated clockwise by [rotation], mirrored when [mirrored], then
/// placed in a [viewWidth] x [viewHeight] view by [fit]; view coordinates
/// are multiplied by [devicePixelRatio] (1 for logical pixels).
@immutable
final class QrViewport {
  /// Creates a viewport.
  const factory({
    required int imageWidth,
    required int imageHeight,
    required double viewWidth,
    required double viewHeight,
    int rotation,
    bool mirrored,
    QrFit fit,
    double devicePixelRatio,
  }) = QrViewport._;

  const new _({
    required this.imageWidth,
    required this.imageHeight,
    required this.viewWidth,
    required this.viewHeight,
    this.rotation = 0,
    this.mirrored = false,
    this.fit = QrFit.cover,
    this.devicePixelRatio = 1,
  });

  /// Image width in pixels, as captured.
  final int imageWidth;

  /// Image height in pixels, as captured.
  final int imageHeight;

  /// View width.
  final double viewWidth;

  /// View height.
  final double viewHeight;

  /// Clockwise rotation that makes the image upright: 0, 90, 180 or 270.
  final int rotation;

  /// Whether the preview is mirrored (front cameras).
  final bool mirrored;

  /// How the rotated image fills the view.
  final QrFit fit;

  /// Factor from view coordinates to output coordinates.
  final double devicePixelRatio;

  bool get _swap => rotation == 90 || rotation == 270;
  double get _rw => (_swap ? imageHeight : imageWidth).toDouble();
  double get _rh => (_swap ? imageWidth : imageHeight).toDouble();
  double get _w => imageWidth.toDouble();
  double get _h => imageHeight.toDouble();
  ({double sx, double sy, double dx, double dy}) get _p =>
      placement(_rw, _rh, viewWidth, viewHeight, fit);

  /// The view position of image point ([x], [y]).
  ({double x, double y}) toView(double x, double y) {
    final (rx, ry) = rotatePoint(x, y, _w, _h, rotation);
    final mx = mirrored ? _rw - rx : rx;
    final p = _p;
    final r = devicePixelRatio;
    return (x: (p.dx + mx * p.sx) * r, y: (p.dy + ry * p.sy) * r);
  }

  /// The image position of view point ([x], [y]); inverse of [toView].
  ({double x, double y}) toImage(double x, double y) {
    final p = _p;
    final rx = (x / devicePixelRatio - p.dx) / p.sx;
    final ry = (y / devicePixelRatio - p.dy) / p.sy;
    final (ix, iy) = unrotatePoint(
      mirrored ? _rw - rx : rx,
      ry,
      _w,
      _h,
      rotation,
    );
    return (x: ix, y: iy);
  }

  /// [points] in view coordinates.
  List<({double x, double y})> pointsToView(List<QrPoint> points) => [
    for (final p in points) toView(p.x.toDouble(), p.y.toDouble()),
  ];
}
