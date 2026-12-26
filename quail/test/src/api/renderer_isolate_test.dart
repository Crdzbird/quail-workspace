import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  final code = const QrEncoder().encode('https://example.com/renderer');

  group('QrRenderer', () {
    test('builds on an isolate with identical path IR', () async {
      const renderer = QrRenderer(
        style: QrStyle(silhouette: QrSilhouette.circle),
      );
      final local = renderer.geometry(code);
      final remote = await renderer.geometryInBackground(code);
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
