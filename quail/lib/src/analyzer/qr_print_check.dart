import 'dart:math' as math;

import 'package:quail/src/analyzer/qr_camera.dart';

/// How large to print a code so a camera reads it (ADR 0033). Sizes are in
/// millimetres and `modules` is the code's width in modules with its quiet
/// zone, such as `QrGeometry.widthModules`.
///
/// A code reads when each module covers [pixelsPerModule] frame pixels (the
/// reader's own threshold, `QrHintPolicy.minModulePixels`) and the code
/// fits within [maxFrameShare] of the frame's short side. A [printDpi]
/// also asks for [dotsPerModule] printer dots per module.
final class QrPrintCheck {
  /// Creates a check.
  const factory({
    QrCamera camera,
    double pixelsPerModule,
    double maxFrameShare,
    double? printDpi,
    double dotsPerModule,
  }) = QrPrintCheck._;

  const new _({
    this.camera = QrCamera.phone,
    this.pixelsPerModule = 3,
    this.maxFrameShare = 0.9,
    this.printDpi,
    this.dotsPerModule = 2,
  });

  /// The camera.
  final QrCamera camera;

  /// Frame pixels each module needs.
  final double pixelsPerModule;

  /// Largest share of the frame's short side the code may cover.
  final double maxFrameShare;

  /// Printer resolution in dots per inch, or null for no printer bound.
  final double? printDpi;

  /// Printer dots each module needs when [printDpi] is set.
  final double dotsPerModule;

  double get _printModule => switch (printDpi) {
    final dpi? => dotsPerModule / dpi * 25.4,
    null => 0,
  };

  /// The smallest printed width that reads from [distance] away.
  double minimumWidth(double modules, {required double distance}) =>
      modules *
      math.max(pixelsPerModule * distance / camera.focalPixels, _printModule);

  /// The largest printed width that still fits the frame from [distance].
  double maximumWidth({required double distance}) =>
      maxFrameShare * camera.frameHeight * distance / camera.focalPixels;

  /// The farthest distance a code printed [width] wide reads from.
  double maximumDistance(double modules, {required double width}) =>
      width / modules * camera.focalPixels / pixelsPerModule;

  /// The nearest distance a code printed [width] wide still fits the frame
  /// from. Phones also cannot focus closer than about 10 cm.
  double minimumDistance({required double width}) =>
      width * camera.focalPixels / (maxFrameShare * camera.frameHeight);

  /// Whether a code printed [width] wide reads from [distance] away.
  bool reads(
    double modules, {
    required double width,
    required double distance,
  }) =>
      width >= minimumWidth(modules, distance: distance) &&
      width <= maximumWidth(distance: distance);
}
