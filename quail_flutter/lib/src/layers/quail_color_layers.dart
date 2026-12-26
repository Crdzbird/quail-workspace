import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/layers/color_layers_painter.dart';

/// A colour-layered code (ADR 0077): three codes in one symbol, the first
/// in luma for any scanner, two more in chroma for `readColorLayers`.
/// Make [layers] with `colorLayers`.
final class QuailColorLayers extends StatelessWidget {
  /// Draws [layers].
  const factory({required QrColorLayers layers, int quietZone, Key? key}) =
      QuailColorLayers._;

  const new _({required this.layers, this.quietZone = 4, super.key});

  /// The three codes.
  final QrColorLayers layers;

  /// White margin in modules.
  final int quietZone;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: CustomPaint(painter: ColorLayersPainter(layers, quietZone)),
  );
}
