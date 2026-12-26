import 'package:quail_flutter/src/motion/effect_model.dart' as model;
import 'package:quail_flutter/src/motion/qr_module_effect.dart';

/// Whether a [QrModuleEffect] keeps a code readable while it plays.
extension QrEffectScannability on QrModuleEffect {
  /// The scale and opacity at or above which every frame of an effect stays
  /// scannable (decode tests in `test/motion/motion_decode_test.dart`).
  static const double scannableFloor = model.scannableFloor;

  /// Whether every module of a code of [size] modules ends at full opacity
  /// and size at the end of a transition.
  bool scannableWhenSettled({int size = 21}) =>
      model.scannableWhenSettled(this, size: size);

  /// Whether every frame, at any progress, keeps modules at or above
  /// [scannableFloor], so a repeating animation never leaves scannable
  /// range.
  bool get scannableThroughout => model.scannableThroughout(this);
}
