import 'package:flutter/scheduler.dart';
import 'package:quail_flutter/src/motion/module_shaders.dart';
import 'package:quail_flutter/src/motion/motion_clock.dart';
import 'package:quail_flutter/src/motion/quail_motion.dart';
import 'package:quail_flutter/src/motion/scene_transition.dart';
import 'package:quail_flutter/src/motion/transition_builder.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';

/// Starts and ends the transitions of one `QuailCode` (ADR 0016).
final class MotionDriver {
  /// Creates a driver ticking with [vsync].
  factory(TickerProvider vsync) = MotionDriver._;

  new _(TickerProvider vsync) {
    clock = MotionClock(vsync, _end);
  }

  /// The progress; painters repaint when it notifies.
  late final MotionClock clock;

  QuailScene? _shown;
  QuailBrushes? _shownBrushes;

  /// The running transition, or null when settled.
  SceneTransition? transition;

  /// The module shader load started with the first motion, if any.
  Future<void>? shaders;

  /// Applies [motion] and [reduced] motion, then starts a transition when
  /// [scene] or [brushes] changed. A [quiet] change (a logo's measured
  /// artwork, ADR 0031) replaces the scene without a transition.
  void sync(
    QuailMotion? motion,
    QuailScene? scene,
    QuailBrushes brushes, {
    required bool reduced,
    bool quiet = false,
  }) {
    if (motion != null) {
      shaders ??= loadModuleProgram();
    }
    clock.configure(motion, reduced: reduced);
    if (quiet && scene != null && brushes == _shownBrushes) {
      _shown = scene;
      return;
    }
    update(scene, brushes);
  }

  /// Progress of [transition], 1 when settled or held.
  double get progress => transition == null ? 1 : clock.value;

  /// Starts a transition when [scene] or [brushes] changed.
  void update(QuailScene? scene, QuailBrushes brushes) {
    if (scene == null || (scene == _shown && brushes == _shownBrushes)) {
      return;
    }
    final from = _shown;
    final fromBrushes = _shownBrushes ?? brushes;
    _shown = scene;
    _shownBrushes = brushes;
    _end();
    final motion = clock.motion;
    final explicit = motion?.driver != null;
    if (motion == null ||
        clock.reduced ||
        (from == null && !motion.revealOnStart && !explicit)) {
      return;
    }
    transition = buildTransition(
      from: explicit ? null : from,
      to: scene,
      fromBrushes: explicit ? brushes : fromBrushes,
      toBrushes: brushes,
      effect: motion.effect,
    );
    clock.restart();
  }

  void _end() {
    transition?.dispose();
    transition = null;
  }

  /// Releases the clock and the transition.
  void dispose() {
    clock.dispose();
    _end();
  }
}
