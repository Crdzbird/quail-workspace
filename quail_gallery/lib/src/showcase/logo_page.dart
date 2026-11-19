import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';

const _sizes = [4.0, 7.0, 10.0, 14.0];

/// Logos placed by the error correction budget (R5): each tile asks for a
/// bigger logo; the solver raises the level or shrinks it to fit.
Widget logoPage() {
  return codeGrid([
    for (final size in _sizes)
      for (final shape in LogoShape.values)
        labelledCode(
          '${shape.name} ${size.toInt()} modules',
          QuailCode(
            data: 'https://example.com/logo/$size',
            style: const QrStyle(
              data: ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
            ),
            logo: QuailLogo(
              image: const AssetImage('assets/logo.png'),
              spec: QrLogo(
                width: size,
                height: size,
                shape: shape,
                cornerRadius: size / 4,
              ),
            ),
          ),
        ),
  ]);
}
