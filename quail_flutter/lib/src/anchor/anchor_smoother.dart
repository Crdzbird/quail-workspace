import 'dart:ui';

/// Smooths a code's corners across frames for an anchored overlay
/// (ADR 0073): each frame moves the shown corners [smoothing] of the way
/// toward the corners read, which calms jitter; a jump of more than
/// [snap] times the code's size, a new code, snaps at once; a code missing
/// for up to [holdFrames] frames stays where it was, then is gone.
final class AnchorSmoother {
  /// Creates a smoother.
  factory({double smoothing, double snap, int holdFrames}) = AnchorSmoother._;

  new _({this.smoothing = 0.5, this.snap = 0.5, this.holdFrames = 3});

  /// Share of the way to the new corners moved per frame, 0 to 1; 1 does
  /// not smooth.
  final double smoothing;

  /// A move of the centre larger than this share of the code's side
  /// snaps instead of easing.
  final double snap;

  /// Frames without the code before the corners are dropped.
  final int holdFrames;

  List<Offset>? _shown;
  int _missed = 0;

  /// The corners shown, or null when there is no code.
  List<Offset>? get corners => _shown;

  /// Takes the [corners] read in the next frame, null when it had no code,
  /// and returns the corners to show.
  List<Offset>? add(List<Offset>? corners) {
    final shown = _shown;
    if (corners == null) {
      _missed++;
      return _shown = _missed > holdFrames ? null : shown;
    }
    _missed = 0;
    if (shown == null || _jump(shown, corners)) {
      return _shown = List.of(corners);
    }
    return _shown = [
      for (var i = 0; i < 4; i++) Offset.lerp(shown[i], corners[i], smoothing)!,
    ];
  }

  bool _jump(List<Offset> a, List<Offset> b) {
    final ca = (a[0] + a[1] + a[2] + a[3]) / 4;
    final cb = (b[0] + b[1] + b[2] + b[3]) / 4;
    final side = (b[0] - b[1]).distance + (b[1] - b[2]).distance;
    return (ca - cb).distance > snap * side / 2;
  }
}
