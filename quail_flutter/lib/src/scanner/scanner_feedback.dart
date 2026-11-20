import 'package:flutter/foundation.dart';

/// What happens when a code is confirmed (ADR 0020).
@immutable
final class ScannerFeedback {
  /// Creates feedback settings.
  const factory({bool haptics, VoidCallback? onSound, bool freezeOnResult}) =
      ScannerFeedback._;

  const new _({this.haptics = true, this.onSound, this.freezeOnResult = false});

  /// Whether to vibrate briefly.
  final bool haptics;

  /// Called to play a sound; quail has no audio dependency.
  final VoidCallback? onSound;

  /// Whether to hold the preview on the result.
  final bool freezeOnResult;
}
