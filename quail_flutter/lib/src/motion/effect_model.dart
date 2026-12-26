import 'dart:math' as math;

import 'package:quail_flutter/src/motion/qr_effect_easing.dart';
import 'package:quail_flutter/src/motion/qr_effect_look.dart';
import 'package:quail_flutter/src/motion/qr_effect_order.dart';
import 'package:quail_flutter/src/motion/qr_module_effect.dart';

/// The scale and opacity at or above which every frame of an effect stays
/// scannable (decode tests in `test/motion_decode_test.dart`).
const double scannableFloor = 0.8;

double _fract(double v) => v - v.floorToDouble();

double _corner(double fx, double fy) => math.max(
  math.max(
    math.sqrt(fx * fx + fy * fy),
    math.sqrt((1 - fx) * (1 - fx) + fy * fy),
  ),
  math.max(
    math.sqrt(fx * fx + (1 - fy) * (1 - fy)),
    math.sqrt((1 - fx) * (1 - fx) + (1 - fy) * (1 - fy)),
  ),
);

/// Delay from 0 to 1 of the module at column [x], row [y] of an [n] x [n]
/// code. Mirrors `shaders/quail_modules.frag`.
double moduleDelay(QrModuleEffect e, int x, int y, int n) {
  final cx = (x + 0.5) / n;
  final cy = (y + 0.5) / n;
  switch (e.order) {
    case QrEffectOrder.together:
      return 0;
    case QrEffectOrder.reading:
      return (y * n + x) / math.max(n * n - 1, 1);
    case QrEffectOrder.radial:
      final fx = (e.focus.x + 1) / 2;
      final fy = (e.focus.y + 1) / 2;
      final d = math.sqrt((cx - fx) * (cx - fx) + (cy - fy) * (cy - fy));
      return (d / math.max(_corner(fx, fy), 1e-4)).clamp(0, 1);
    case QrEffectOrder.linear:
      final dx = e.direction.x;
      final dy = e.direction.y;
      final lo = math.min(math.min(0, dx), math.min(dy, dx + dy));
      final hi = math.max(math.max(0, dx), math.max(dy, dx + dy));
      return ((cx * dx + cy * dy - lo) / math.max(hi - lo, 1e-4)).clamp(0, 1);
    case QrEffectOrder.random:
      return _fract(math.sin(x * 12.9898 + y * 78.233) * 43758.5453);
  }
}

/// Eased progress of a module with [delay] at global progress [t].
double moduleProgress(QrModuleEffect e, double delay, double t) {
  final spread = math.max(e.spread, 1e-4);
  final p = ((t - delay * (1 - spread)) / spread).clamp(0.0, 1.0);
  switch (e.easing) {
    case QrEffectEasing.linear:
      return p;
    case QrEffectEasing.smooth:
      return p * p * (3 - 2 * p);
    case QrEffectEasing.easeOut:
      final q = 1 - p;
      return 1 - q * q * q;
  }
}

/// Opacity and scale of a module whose progress is [progress].
({double alpha, double scale}) moduleLook(QrModuleEffect e, double progress) {
  final v = e.floor + (1 - e.floor) * progress;
  return (
    alpha: e.look == QrEffectLook.scale ? 1 : v,
    scale: e.look == QrEffectLook.fade ? 1 : v,
  );
}

/// Whether every module of a code of [size] modules ends at full opacity
/// and size at the end of a transition with [e].
bool scannableWhenSettled(QrModuleEffect e, {int size = 21}) {
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final p = moduleProgress(e, moduleDelay(e, x, y, size), 1);
      final look = moduleLook(e, p);
      if (look.alpha < 1 || look.scale < 1) {
        return false;
      }
    }
  }
  return true;
}

/// Whether every frame of [e], at any progress, keeps modules at or above
/// [scannableFloor], so a repeating animation never leaves scannable range.
bool scannableThroughout(QrModuleEffect e) => e.floor >= scannableFloor;
