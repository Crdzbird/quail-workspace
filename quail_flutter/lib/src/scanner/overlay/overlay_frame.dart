import 'dart:ui';

import 'package:flutter/foundation.dart';

/// What overlays draw from, in view coordinates (ADR 0020).
@immutable
final class OverlayFrame {
  /// Creates a frame.
  const factory({
    required Size size,
    required Rect window,
    required Path windowPath,
    List<List<Offset>> codes,
    double phase,
    double success,
    bool motion,
  }) = OverlayFrame._;

  const new _({
    required this.size,
    required this.window,
    required this.windowPath,
    this.codes = const [],
    this.phase = 0,
    this.success = 0,
    this.motion = true,
  });

  /// The view size.
  final Size size;

  /// The scan window's bounds.
  final Rect window;

  /// The scan window's outline.
  final Path windowPath;

  /// The corners of each code read in the latest frame, clockwise from the
  /// code's top left.
  final List<List<Offset>> codes;

  /// A repeating animation value from 0 to 1.
  final double phase;

  /// Progress from 0 to 1 since the last confirmed code.
  final double success;

  /// False when the platform asks for reduced motion: draw still states.
  final bool motion;
}
