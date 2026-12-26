import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/anchor/quail_anchor_state.dart';
import 'package:quail_flutter/src/scanner/preview_geometry.dart';
import 'package:quail_flutter/src/scanner/preview_source.dart';
import 'package:quail_flutter/src/scanner/scanner_controller.dart';

/// A widget pinned onto the code in a live camera view (ADR 0073): [child]
/// is laid out in a box of [size], and that box is drawn onto the first
/// code of each frame with a perspective transform from the code's four
/// corners, so it tilts and moves with the code; the corners are smoothed
/// across frames. Put it in a `Stack` over a `QuailScanner` of the same
/// size and [fit]; [QuailAnchor.of] takes the scanner's controller.
final class QuailAnchor extends StatefulWidget {
  /// Creates an anchor over [frames] read from a preview with [geometry].
  const factory({
    required ValueListenable<QrScanFrame?> frames,
    required ValueListenable<PreviewGeometry?> geometry,
    required Widget child,
    Size size,
    QrFit fit,
    double smoothing,
    Key? key,
  }) = QuailAnchor._;

  const new _({
    required this.frames,
    required this.geometry,
    required this.child,
    this.size = const Size.square(100),
    this.fit = QrFit.cover,
    this.smoothing = 0.5,
    super.key,
  });

  /// An anchor over [controller]'s frames and its source's preview.
  factory of(
    ScannerController controller, {
    required Widget child,
    Size size = const Size.square(100),
    QrFit fit = QrFit.cover,
  }) => QuailAnchor(
    frames: controller.frame,
    geometry: switch (controller.source) {
      final PreviewSource s => s.geometry,
      _ => ValueNotifier(null),
    },
    size: size,
    fit: fit,
    child: child,
  );

  /// The frames read, such as `ScannerController.frame`.
  final ValueListenable<QrScanFrame?> frames;

  /// How frames relate to the preview, such as `PreviewSource.geometry`.
  final ValueListenable<PreviewGeometry?> geometry;

  /// What is pinned onto the code.
  final Widget child;

  /// The box [child] is laid out in; its corners land on the code's.
  final Size size;

  /// How the preview fills the view, as given to the scanner.
  final QrFit fit;

  /// Share of the way to each frame's corners moved per frame, 0 to 1.
  final double smoothing;

  @override
  State<QuailAnchor> createState() => QuailAnchorState();
}
