import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';

const _shares = [0.15, 0.2, 0.25, 0.28];

/// Logos sized as a share of the code's width (R5, ADR 0015): the widget
/// picks the smallest version and level where each one fits.
Widget logoPage() {
  return codeGrid([
    for (final share in _shares)
      for (final shape in LogoShape.values)
        labelledCode(
          '${shape.name} ${(share * 100).round()}%',
          QuailCode(
            data: 'https://example.com/logo/$share',
            style: const QrStyle(
              data: ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
            ),
            logo: QuailLogo(
              image: const AssetImage('assets/logo.png'),
              spec: QrLogo.share(share, shape: shape, cornerRadius: 0.25),
            ),
          ),
        ),
  ]);
}
