import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';

const _shares = [0.15, 0.2, 0.25, 0.28];
const _mark = AssetImage('assets/mark.png');

QuailCode _embedded(String name, {bool follow = true, bool tint = false}) =>
    QuailCode(
      data: 'https://example.com/logo/$name',
      style: const QrStyle(
        data: ModuleStyle(shape: ModuleShape.rounded, scale: 0.9),
        finderFrame: EyeStyle(shape: EyeShape.squircle),
        finderBall: EyeStyle(shape: EyeShape.squircle),
      ),
      brushes: const QuailBrushes(
        foreground: LinearGradientBrush(
          colors: [Color(0xFF22303C), Color(0xFFC4572A)],
        ),
      ),
      logo: QuailLogo(
        image: _mark,
        spec: const QrLogo.share(0.3),
        followArtwork: follow,
        tint: tint,
      ),
    );

QuailCode _label(String text) => QuailCode(
  data: 'https://example.com/label/${text.length}',
  style: const QrStyle(
    data: ModuleStyle(shape: ModuleShape.rounded, scale: 0.9),
  ),
  brushes: const QuailBrushes(
    foreground: LinearGradientBrush(
      colors: [Color(0xFF1B3A5C), Color(0xFF0E7C66)],
    ),
  ),
  logo: QuailLogo.text(text, share: 0.5),
);

/// Logos sized as a share of the code's width (R5, ADR 0015), words carved
/// into the code (ADR 0034), and logos
/// the code wraps (ADR 0031): the modules follow the visible artwork, and
/// a tinted logo takes the code's gradient.
Widget logoPage() {
  return codeGrid([
    labelledCode('wraps the artwork', _embedded('wrap')),
    labelledCode('tinted', _embedded('tint', tint: true)),
    labelledCode('whole box cleared', _embedded('box', follow: false)),
    labelledCode('label: SCAN ME', _label('SCAN ME')),
    labelledCode('label: MENU', _label('MENU')),
    labelledCode('label: TABLE 12', _label('TABLE 12')),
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
