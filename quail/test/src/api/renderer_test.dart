import 'dart:convert';

import 'package:quail/quail.dart';
import 'package:quail/spike.dart';
import 'package:test/test.dart';

void main() {
  final code = const QrEncoder().encode('https://example.com/renderer');

  group('QrRenderer', () {
    test('builds layers with consistent views', () {
      final geometry = const QrRenderer(style: QrStyle(timingAsData: false))
          .geometry(code);
      expect(geometry.widthModules, code.size + 8);
      expect(geometry.heightModules, geometry.widthModules);
      final roles = geometry.layers.map((l) => l.role).toList();
      expect(roles, containsAll([LayerRole.data, LayerRole.timing]));
      for (final layer in geometry.layers) {
        var points = 0;
        var moves = 0;
        for (final v in layer.verbs) {
          points += PathVerb.values[v].pointCount;
          moves += v == PathVerb.move.index ? 1 : 0;
        }
        expect(layer.points, hasLength(2 * points));
        expect(layer.groups, hasLength(moves));
      }
      final finders = geometry.layers.firstWhere(
        (l) => l.role == LayerRole.finderFrame,
      );
      expect(finders.groups.toSet(), {0, 1, 2});
    });

    test('rasterized geometry decodes to the payload', () {
      final raster = const QrRenderer(
        style: QrStyle(
          data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
        ),
      ).geometry(code).rasterize(6);
      expect(raster.gray, hasLength(raster.width * raster.height));
      final decoded = spikeDecodeGray8(
        raster.gray,
        raster.width,
        raster.height,
      );
      expect(decoded.text, 'https://example.com/renderer');
    });

    test('exports SVG and PDF with title and colours', () {
      final geometry = const QrRenderer().geometry(code);
      const options = QrExportOptions(
        title: 'Link <here>',
        description: 'demo',
        fills: {LayerRole.finderFrame: QrColor(0xFFCC0000)},
        widthPx: 300,
        backgroundRadius: 2,
      );
      final svg = geometry.toSvg(options);
      expect(svg, contains('aria-label="Link &lt;here&gt;"'));
      expect(svg, contains('fill="#cc0000"'));
      expect(svg, contains('width="300"'));
      final pdf = ascii.decode(geometry.toPdf(options), allowInvalid: true);
      expect(pdf, startsWith('%PDF-1.4'));
      expect(pdf, contains('/Title <FEFF'));
    });

    test('builds on an isolate with identical path IR', () async {
      const renderer = QrRenderer(
        style: QrStyle(silhouette: Silhouette.circle),
      );
      final local = renderer.geometry(code);
      final remote = await renderer.geometryInIsolate(code);
      expect(remote.ir, local.ir);
      expect(remote.layers, hasLength(local.layers.length));
    });

    test('reports invalid styles and options from the core', () {
      Matcher fails(String operation) => throwsA(
        isA<QuailException>()
            .having((e) => e.operation, 'operation', operation)
            .having((e) => e.status, 'status', 1)
            .having((e) => e.toString(), 'text', contains('invalid argument')),
      );
      expect(
        () =>
            const QrRenderer(style: QrStyle(data: ModuleStyle(radius: 0.75)))
                .geometry(code),
        fails('geometry'),
      );
      final geometry = const QrRenderer().geometry(code);
      expect(
        () => geometry.toPdf(const QrExportOptions(modulePoints: 0)),
        fails('pdf'),
      );
      expect(
        () => geometry.toSvg(const QrExportOptions(widthPx: -1)),
        fails('svg'),
      );
      expect(() => geometry.rasterize(0), fails('rasterize'));
    });
  });
}
