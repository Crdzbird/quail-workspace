import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:quail_flutter/src/motion/quail_motion.dart';

/// The progress of a `QuailCode`'s motion: its own controller or the
/// app's driver, forced to 1 (settled) while held or with reduced motion.
final class MotionClock extends ChangeNotifier
    implements ValueListenable<double> {
  /// Creates a clock ticking with [vsync]; [onSettled] runs when an
  /// implicit transition completes.
  factory(TickerProvider vsync, VoidCallback onSettled) = MotionClock._;

  new _(this._vsync, this._onSettled);

  final TickerProvider _vsync;
  final VoidCallback _onSettled;
  AnimationController? _controller;
  bool _touched = false;

  /// Whether the platform asks for reduced motion.
  bool reduced = false;

  /// The current motion, or null without one.
  QuailMotion? motion;

  /// Whether the settled frame is forced.
  bool get held => _touched || reduced || (motion?.hold?.value ?? false);

  @override
  double get value {
    final source = motion?.driver ?? _controller;
    if (held || source == null) {
      return 1;
    }
    return motion!.curve.transform(source.value.clamp(0, 1));
  }

  /// Applies [next] and the platform's reduced-motion setting.
  void configure(QuailMotion? next, {required bool reduced}) {
    this.reduced = reduced;
    if (next == motion) {
      return;
    }
    motion?.driver?.removeListener(notifyListeners);
    motion?.hold?.removeListener(_onHold);
    motion = next;
    next?.driver?.addListener(notifyListeners);
    next?.hold?.addListener(_onHold);
    if (next != null && next.driver == null) {
      (_controller ??= AnimationController(vsync: _vsync)
                ..addListener(notifyListeners)
                ..addStatusListener(_onStatus))
              .duration =
          next.duration;
    }
  }

  /// Starts an implicit transition from 0, or repaints for an explicit one.
  void restart() {
    final controller = _controller;
    if (motion?.driver == null && controller != null) {
      controller.forward(from: 0);
      return;
    }
    notifyListeners();
  }

  /// Holds the settled frame while a pointer is down.
  void touch({required bool down}) {
    _touched = down;
    _onHold();
  }

  void _onHold() {
    final controller = _controller;
    if (held && controller != null && controller.isAnimating) {
      controller.value = 1;
    }
    notifyListeners();
  }

  void _onStatus(AnimationStatus status) {
    if (status.isCompleted && motion?.driver == null) {
      _onSettled();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    configure(null, reduced: false);
    _controller?.dispose();
    super.dispose();
  }
}
