import 'package:quail/src/api/module_shape.dart';

/// Module sizes of the size row, in millimetres, largest first.
const List<double> cardSizes = [0.7, 0.5, 0.4, 0.33, 0.27, 0.22, 0.18, 0.15];

/// Contrasts of the contrast row, 1 for black ink, falling.
const List<double> cardContrasts = [1, 0.7, 0.5, 0.35, 0.25, 0.18, 0.12, 0.08];

/// Printed blur of the blur row: Gaussian spread in millimetres.
const List<double> cardBlurs = [0, 0.06, 0.1, 0.14, 0.18, 0.22, 0.27, 0.33];

/// Module shapes of the shape row, plain squares first.
const List<ModuleShape> cardShapes = [
  ModuleShape.square,
  ModuleShape.rounded,
  ModuleShape.connected,
  ModuleShape.liquid,
  ModuleShape.barsHorizontal,
  ModuleShape.circle,
  ModuleShape.diamond,
  ModuleShape.chain,
];

/// Module size of the contrast and blur rows, in millimetres.
const double cardBaseModuleMm = 0.6;

/// Module size of the shape row, in millimetres.
const double cardShapeModuleMm = 0.3;
