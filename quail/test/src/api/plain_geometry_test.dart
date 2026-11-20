import 'package:quail/quail.dart';
import 'package:quail/src/api/plain_geometry.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();

  test('plain squares match the core canvas and dark modules', () {
    final code = const QrEncoder().encode('https://example.com/plain');
    final core = const QrRenderer().geometry(code);
    final plain = plainGeometry(code, 4);
    expect(plain.width, core.width);
    expect(plain.height, core.height);
    expect(
      plain.layers.single.groups,
      hasLength(code.modules.where((m) => m != 0).length),
    );
  });

  test('only square module styles are plain', () {
    expect(isPlainStyle(const QrStyle(quietZone: 2)), isTrue);
    expect(isPlainStyle(QrStyle(silhouette: QrSilhouette.heart)), isFalse);
    expect(
      isPlainStyle(const QrStyle(finderBall: EyeStyle(shape: EyeShape.circle))),
      isFalse,
    );
  });
}
