import 'dart:math' as math;

import 'package:quail/src/api/keyed_value.dart';

/// A camera as a scanner sees it (ADR 0033): the frame it reads and the
/// field of view across its wide side.
final class QrCamera with KeyedValue {
  /// Creates a camera. [fieldOfView] is in degrees across [frameWidth].
  const factory({double fieldOfView, int frameWidth, int frameHeight}) =
      QrCamera._;

  const new _({
    this.fieldOfView = 70,
    this.frameWidth = 1280,
    this.frameHeight = 720,
  });

  /// A phone's main camera streaming the 720p frames quail_camera reads by
  /// default; 70 degrees is a typical main lens (about 26 mm equivalent).
  static const QrCamera phone = QrCamera();

  /// Horizontal field of view in degrees.
  final double fieldOfView;

  /// Frame width in pixels.
  final int frameWidth;

  /// Frame height in pixels.
  final int frameHeight;

  /// Pixels per unit of size at unit distance: an object `s` wide at
  /// distance `d` covers `s * focalPixels / d` pixels.
  double get focalPixels =>
      frameWidth / 2 / math.tan(fieldOfView / 2 * math.pi / 180);

  @override
  Object get valueKey => (fieldOfView, frameWidth, frameHeight);
}
