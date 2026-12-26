@TestOn('browser')
library;

import 'package:quail/quail.dart';
import 'package:test/test.dart';

Future<void> main() async {
  final backend = await Quail.initialize(
    scriptUrl: Uri.base.resolve('missing-quail.js'),
  );

  test('a module that cannot load leaves the Dart fallback', () {
    expect(backend, QuailBackend.dartFallback);
    expect(Quail.backend, QuailBackend.dartFallback);
  });

  test('encoding uses the pure-Dart encoder', () {
    final code = const QrEncoder().encode('https://example.com/fallback');
    expect(code.version, 3);
  });

  test('plain styles draw square modules in Dart', () {
    final code = const QrEncoder().encode('https://example.com/fallback');
    final geometry = const QrRenderer().geometry(code);
    final dark = code.modules.where((m) => m != 0).length;
    expect(geometry.layers.single.groups, hasLength(dark));
    expect(geometry.widthModules, code.size + 8);
  });

  test('shapes, logos and exports report CoreUnavailableException', () {
    final code = const QrEncoder().encode('https://example.com/fallback');
    expect(
      () =>
          const QrRenderer(style: QrStyle(silhouette: QrSilhouette.circle))
              .geometry(code),
      throwsA(isA<CoreUnavailableException>()),
    );
    expect(
      () => solveLogo(code, const QrLogo(width: 5, height: 5)),
      throwsA(isA<CoreUnavailableException>()),
    );
    expect(
      () => const QrRenderer().geometry(code).toSvg(),
      throwsA(isA<CoreUnavailableException>()),
    );
  });
}
