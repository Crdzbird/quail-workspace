import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  test('round-trips every rotation, mirror, fit and pixel ratio', () {
    for (final rotation in [0, 90, 180, 270]) {
      for (final mirrored in [false, true]) {
        for (final fit in QrFit.values) {
          final v = QrViewport(
            imageWidth: 640,
            imageHeight: 480,
            viewWidth: 300,
            viewHeight: 500,
            rotation: rotation,
            mirrored: mirrored,
            fit: fit,
            devicePixelRatio: 2,
          );
          for (final (x, y) in [(0.0, 0.0), (640.0, 480.0), (123.0, 45.0)]) {
            final view = v.toView(x, y);
            final back = v.toImage(view.x, view.y);
            expect(
              back.x,
              closeTo(x, 1e-9),
              reason: '$rotation $mirrored $fit',
            );
            expect(back.y, closeTo(y, 1e-9));
          }
        }
      }
    }
  });

  test('places images by fit, rotation and mirror', () {
    const cover = QrViewport(
      imageWidth: 640,
      imageHeight: 480,
      viewWidth: 300,
      viewHeight: 400,
      rotation: 90,
    );
    expect(cover.toView(0, 0), (x: 300.0, y: 0.0));
    expect(cover.toView(640, 480), (x: 0.0, y: 400.0));
    const contain = QrViewport(
      imageWidth: 200,
      imageHeight: 100,
      viewWidth: 100,
      viewHeight: 100,
      fit: QrFit.contain,
    );
    expect(contain.toView(0, 0), (x: 0.0, y: 25.0));
    const fill = QrViewport(
      imageWidth: 200,
      imageHeight: 100,
      viewWidth: 100,
      viewHeight: 100,
      fit: QrFit.fill,
      mirrored: true,
    );
    expect(fill.toView(0, 100), (x: 100.0, y: 100.0));
    expect(fill.pointsToView(const [QrPoint(200, 0)]), [(x: 0.0, y: 0.0)]);
  });
}
