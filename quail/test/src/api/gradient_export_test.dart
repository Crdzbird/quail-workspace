import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const _teal = QrColor(0xFF0E7C86);
const _indigo = QrColor(0xFF3A1C9E);
const _red = QrColor(0xFFC0392B);
const _url = 'https://example.com/gradient';

int _count(String text, String part) => part.allMatches(text).length;

Future<void> main() async {
  await useCore();
  final code = const QrEncoder().encode(_url);
  final g = const QrRenderer(
    style: QrStyle(
      silhouette: QrSilhouette.circle,
      silhouetteFit: SilhouetteFit.seamless,
    ),
  ).geometry(code);

  test('layers without their own fill take the gradient in the SVG', () {
    final svg = g.toSvg(
      const QrExportOptions(
        fills: {LayerRole.finderFrame: _red},
        gradient: QrLinearGradient(colors: [_teal, _indigo], angle: 90),
      ),
    );
    expect(_count(svg, '<linearGradient '), 1);
    final half = g.width ~/ 2;
    expect(svg, contains('x1="$half" y1="0" x2="$half" y2="${g.height}"'));
    expect(svg, contains('<stop offset="0" stop-color="#0e7c86"/>'));
    expect(svg, contains('<stop offset="1" stop-color="#3a1c9e"/>'));
    expect(svg, contains('fill="#c0392b"'));
    expect(svg, contains('fill="url(#quail-gradient-'));
    expect(svg, isNot(contains('fill="#000000"')));
    expect(g.toSvg(), isNot(contains('linearGradient')));
  });

  test('stops are written and bad gradients are refused', () {
    final svg = g.toSvg(
      const QrExportOptions(
        gradient: QrLinearGradient(
          colors: [_teal, _red, _indigo],
          stops: [0, 0.25, 1],
        ),
      ),
    );
    expect(svg, contains('<stop offset="0.25" stop-color="#c0392b"/>'));
    for (final bad in [
      const QrLinearGradient(colors: [_teal]),
      const QrLinearGradient(colors: [_teal, _red], stops: [1, 0]),
      QrLinearGradient(colors: List.filled(17, _teal)),
    ]) {
      expect(
        () => g.toSvg(QrExportOptions(gradient: bad)),
        throwsA(isA<QuailException>()),
      );
    }
    expect(
      () => g.toSvg(
        const QrExportOptions(
          gradient: QrLinearGradient(
            colors: [_teal, _red, _indigo],
            stops: [0, 0.5],
          ),
        ),
      ),
      throwsArgumentError,
    );
  });

  test('a gradient look exports its gradient, eyes and background', () {
    const options = QrRandomOptions(
      colors: QrRandomColors(modes: [QrFillMode.linearGradient]),
    );
    final look = _url.randomLook(seed: 5, options: options);
    expect(look.colors.mode, QrFillMode.linearGradient);
    final geometry = QrRenderer(style: look.style)
        .geometry(QrEncoder(options: look.encodeOptions).encode(_url));
    final svg = geometry.toSvg(look.exportOptions(title: _url));
    String hex(QrColor c) =>
        '#${(c.argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    expect(_count(svg, '<linearGradient '), 1);
    for (final c in look.colors.fills) {
      expect(svg, contains('stop-color="${hex(c)}"'));
    }
    expect(svg, contains('fill="${hex(look.colors.eyes)}"'));
    expect(svg, contains('fill="${hex(look.colors.background)}"'));
    expect(svg, contains('<title>$_url</title>'));
    expect(const QrVerifier().verifyText(geometry, _url).matches, isTrue);
  });
}
