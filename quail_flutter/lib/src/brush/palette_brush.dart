import 'dart:ui';

import 'package:flutter/foundation.dart' show immutable, listEquals;

import 'package:quail_flutter/src/brush/qr_brush.dart';

/// Colours each module of a layer built with a palette (`QrStyle.
/// paletteSize`, ADR 0025) with one of [colors]: slot s takes entry
/// `s % colors.length`. Layers without palette slots, and motion effects,
/// use the first colour. The contrast guard judges the worst colour.
@immutable
final class PaletteBrush implements QrBrush {
  /// Creates a palette of [colors]; an empty palette paints nothing.
  const factory(List<Color> colors) = PaletteBrush._;

  const new _(this.colors);

  @override
  final List<Color> colors;

  /// A paint for palette slot [slot].
  Paint slotPaint(int slot) => Paint()
    ..color = colors.isEmpty
        ? const Color(0x00000000)
        : colors[slot % colors.length];

  @override
  Paint toPaint(Rect bounds) => slotPaint(0);

  @override
  bool operator ==(Object other) =>
      other is PaletteBrush && listEquals(other.colors, colors);

  @override
  int get hashCode => Object.hashAll(colors);
}
