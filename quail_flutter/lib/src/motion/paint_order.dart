import 'package:quail/quail.dart';

/// Layers in paint order; the logo goes after the timing layer.
const List<LayerRole> paintOrder = [
  LayerRole.decoration,
  LayerRole.decorationEdge,
  LayerRole.data,
  LayerRole.timing,
  LayerRole.alignmentFrame,
  LayerRole.alignmentBall,
  LayerRole.finderFrame,
  LayerRole.finderBall,
];
