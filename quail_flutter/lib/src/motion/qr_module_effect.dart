import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart' show Alignment;
import 'package:quail_flutter/src/motion/qr_effect_easing.dart';
import 'package:quail_flutter/src/motion/qr_effect_look.dart';
import 'package:quail_flutter/src/motion/qr_effect_order.dart';

/// How modules appear, disappear and morph during a transition (R8).
///
/// Each module starts after a delay given by [order] and takes [spread] of
/// the transition; [floor] is its opacity or scale at the start.
@immutable
final class QrModuleEffect {
  /// Creates an effect.
  const factory({
    QrEffectOrder order,
    QrEffectLook look,
    double spread,
    double floor,
    QrEffectEasing easing,
    Alignment focus,
    Alignment direction,
  }) = QrModuleEffect._;

  const new _({
    this.order = QrEffectOrder.together,
    this.look = QrEffectLook.fade,
    this.spread = 1,
    this.floor = 0,
    this.easing = QrEffectEasing.smooth,
    this.focus = Alignment.center,
    this.direction = Alignment.bottomRight,
  }) : assert(spread > 0 && spread <= 1, 'spread is in (0, 1]'),
       assert(floor >= 0 && floor <= 1, 'floor is in [0, 1]');

  /// All modules fade together.
  static const QrModuleEffect fade = QrModuleEffect();

  /// All modules grow together.
  static const QrModuleEffect scale = QrModuleEffect(look: QrEffectLook.scale);

  /// Modules grow outward from the centre.
  static const QrModuleEffect ripple = QrModuleEffect(
    order: QrEffectOrder.radial,
    look: QrEffectLook.scale,
    spread: 0.4,
  );

  /// Modules grow in a diagonal wave.
  static const QrModuleEffect wave = QrModuleEffect(
    order: QrEffectOrder.linear,
    look: QrEffectLook.fadeScale,
    spread: 0.35,
  );

  /// Modules appear in reading order.
  static const QrModuleEffect typewriter = QrModuleEffect(
    order: QrEffectOrder.reading,
    spread: 0.05,
    easing: QrEffectEasing.linear,
  );

  /// The order of the modules.
  final QrEffectOrder order;

  /// What the progress changes.
  final QrEffectLook look;

  /// Share of the transition each module takes, in (0, 1].
  final double spread;

  /// Opacity or scale of a module at the start, from 0 to 1.
  final double floor;

  /// Easing of each module's progress.
  final QrEffectEasing easing;

  /// Centre of a radial order within the code.
  final Alignment focus;

  /// Direction of a linear order, from the centre.
  final Alignment direction;

  @override
  bool operator ==(Object other) =>
      other is QrModuleEffect &&
      other.order == order &&
      other.look == look &&
      other.spread == spread &&
      other.floor == floor &&
      other.easing == easing &&
      other.focus == focus &&
      other.direction == direction;

  @override
  int get hashCode =>
      Object.hash(order, look, spread, floor, easing, focus, direction);
}
