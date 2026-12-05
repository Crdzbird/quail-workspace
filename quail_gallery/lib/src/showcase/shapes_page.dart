import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';

const _radii = CornerRadii(topLeft: 2, bottomRight: 2);

EyeStyle _frame(EyeShape shape) => switch (shape) {
  EyeShape.rounded => const EyeStyle(shape: EyeShape.rounded, radii: _radii),
  EyeShape.diamond || EyeShape.flower || EyeShape.petals => const EyeStyle(),
  _ => EyeStyle(shape: shape),
};

EyeStyle _ball(EyeShape shape) => switch (shape) {
  EyeShape.dotted => const EyeStyle(shape: EyeShape.circle),
  EyeShape.rounded => const EyeStyle(
    shape: EyeShape.rounded,
    radii: CornerRadii(topLeft: 1, bottomRight: 1),
  ),
  _ => EyeStyle(shape: shape),
};

double _scale(ModuleShape module) => switch (module) {
  ModuleShape.chain || ModuleShape.chainFull => 0.7,
  _ => 0.9,
};

/// Every module shape with every eye shape (R3 acceptance).
Widget shapesPage() {
  return codeGrid([
    for (final module in ModuleShape.values)
      for (final eye in EyeShape.values)
        labelledCode(
          '${module.name} / ${eye.name}',
          QuailCode(
            data: 'https://example.com/${module.name}/${eye.name}',
            style: QrStyle(
              data: ModuleStyle(
                shape: module,
                scale: _scale(module),
                radius: 0.4,
              ),
              finderFrame: _frame(eye),
              finderBall: _ball(eye),
            ),
          ),
        ),
  ]);
}
