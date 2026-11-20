import 'dart:convert';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  final code = const QrEncoder().encode('https://example.com/seamless');

  test('seamless decoration sits in the clipped edge layer', () {
    final g = QrRenderer(
      style: QrStyle(
        silhouette: QrSilhouette.heart,
        silhouetteFit: SilhouetteFit.seamless,
      ),
    ).geometry(code);
    final roles = g.layers.map((l) => l.role).toSet();
    expect(roles, contains(LayerRole.decorationEdge));
    expect(roles, isNot(contains(LayerRole.decoration)));
    expect(g.outline, isNotNull);
    final svg = g.toSvg();
    expect(svg, contains('<clipPath id="quail-outline-'));
    expect(svg, contains('clip-path="url(#quail-outline-'));
    expect(utf8.decode(g.toPdf(), allowMalformed: true), contains('W n'));
  });

  test('other fits draw no edge layer', () {
    final g = const QrRenderer(style: QrStyle(silhouette: QrSilhouette.circle))
        .geometry(code);
    final roles = g.layers.map((l) => l.role).toSet();
    expect(roles, isNot(contains(LayerRole.decorationEdge)));
    expect(g.toSvg(), isNot(contains('clipPath')));
  });

  test('a seamless code reads back through the core rasterizer', () {
    final g = QrRenderer(
      style: QrStyle(
        silhouette: QrSilhouette.star,
        silhouetteFit: SilhouetteFit.seamless,
      ),
    ).geometry(code);
    expect(
      const QrVerifier().verifyText(g, 'https://example.com/seamless').matches,
      isTrue,
    );
  });
}
