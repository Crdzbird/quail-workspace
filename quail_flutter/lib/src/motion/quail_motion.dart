import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:quail_flutter/src/motion/qr_module_effect.dart';

/// How a `QuailCode` animates (R8, ADR 0016).
///
/// Without a [driver], changes of data, style or brushes animate over
/// [duration] (payload morphs, shape morphs, colour and gradient
/// cross-fades), and the first appearance reveals the code when
/// [revealOnStart]. With a [driver], its value (0 hidden, 1 shown) reveals
/// the code instead, for example a repeating controller.
@immutable
final class QuailMotion {
  /// Creates a motion.
  const factory({
    Duration duration,
    Curve curve,
    QrModuleEffect effect,
    bool revealOnStart,
    bool pauseOnTouch,
    ValueListenable<bool>? hold,
    Animation<double>? driver,
  }) = QuailMotion._;

  const new _({
    this.duration = const Duration(milliseconds: 600),
    this.curve = Curves.easeInOut,
    this.effect = QrModuleEffect.fade,
    this.revealOnStart = true,
    this.pauseOnTouch = false,
    this.hold,
    this.driver,
  });

  /// Length of implicit transitions.
  final Duration duration;

  /// Curve applied to the whole transition before per-module timing.
  final Curve curve;

  /// How modules move.
  final QrModuleEffect effect;

  /// Reveal the code when it first appears.
  final bool revealOnStart;

  /// Show the settled, scannable code while a pointer is down on it.
  final bool pauseOnTouch;

  /// Show the settled code while this is true, for example while a
  /// scanner is reading it.
  final ValueListenable<bool>? hold;

  /// Drives the reveal explicitly instead of implicit transitions.
  final Animation<double>? driver;

  @override
  bool operator ==(Object other) =>
      other is QuailMotion &&
      other.duration == duration &&
      other.curve == curve &&
      other.effect == effect &&
      other.revealOnStart == revealOnStart &&
      other.pauseOnTouch == pauseOnTouch &&
      identical(other.hold, hold) &&
      identical(other.driver, driver);

  @override
  int get hashCode => Object.hash(
    duration,
    curve,
    effect,
    revealOnStart,
    pauseOnTouch,
    hold,
    driver,
  );
}
