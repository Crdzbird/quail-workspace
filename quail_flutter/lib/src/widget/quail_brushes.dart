import 'dart:ui';

import 'package:flutter/foundation.dart' show immutable, mapEquals;

import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';

/// The brush of every layer: [foreground] unless [fills] overrides it.
@immutable
final class QuailBrushes {
  /// Creates brushes.
  const factory({QrBrush foreground, Map<LayerRole, QrBrush> fills}) =
      QuailBrushes._;

  const new _({
    this.foreground = const SolidBrush(Color(0xFF000000)),
    this.fills = const {},
  });

  /// Default brush of every layer.
  final QrBrush foreground;

  /// Brush per layer role, overriding [foreground].
  final Map<LayerRole, QrBrush> fills;

  /// The brush of [role].
  QrBrush fillOf(LayerRole role) =>
      fills[role] ??
      (role == LayerRole.decorationEdge ? fills[LayerRole.decoration] : null) ??
      foreground;

  @override
  bool operator ==(Object other) =>
      other is QuailBrushes &&
      other.foreground == foreground &&
      mapEquals(other.fills, fills);

  @override
  int get hashCode => Object.hash(
    foreground,
    Object.hashAllUnordered([
      for (final MapEntry(:key, :value) in fills.entries) (key, value),
    ]),
  );
}
