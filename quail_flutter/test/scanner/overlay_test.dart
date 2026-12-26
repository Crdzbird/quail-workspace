import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/scanner/window_crop.dart';

OverlayFrame _frame({
  bool motion = true,
  double success = 0,
  bool codes = true,
}) {
  const window = Rect.fromLTWH(50, 50, 200, 200);
  return OverlayFrame(
    size: const Size(300, 300),
    window: window,
    windowPath: Path()..addRect(window),
    codes: codes
        ? const [
            [
              Offset(80, 80),
              Offset(200, 80),
              Offset(200, 200),
              Offset(80, 200),
            ],
          ]
        : const [],
    phase: 0.25,
    success: success,
    motion: motion,
  );
}

void main() {
  test('every overlay paints in each state', () {
    const overlays = [
      DimOutside(),
      CornerBrackets(),
      ScanLine(),
      Pulse(),
      CodeOutline(),
      SuccessMorph(),
    ];
    for (final f in [
      _frame(),
      _frame(motion: false, success: 1),
      _frame(success: 0.5, codes: false),
    ]) {
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      for (final o in overlays) {
        o.paint(canvas, f);
      }
      expect(recorder.endRecording(), isNotNull);
    }
  });

  test('window shapes, bounds and crops', () {
    const b = Rect.fromLTWH(0, 0, 70, 70);
    for (final shape in [
      WindowShape.rect,
      WindowShape.oval,
      WindowShape.rounded(8),
      for (final s in EyeShape.values)
        WindowShape.fromEye(
          EyeStyle(shape: s, radii: const CornerRadii(topLeft: 2)),
        ),
    ]) {
      expect(shape.build(b).contains(b.center), isTrue);
    }
    const size = Size(400, 200);
    expect(ScanWindow.full.boundsIn(size), Offset.zero & size);
    expect(const ScanWindow(aspect: 0.5).boundsIn(size).width, 70);
    expect(const ScanWindow(aspect: 2).boundsIn(size).height, 70);
    const fixed = Rect.fromLTWH(1, 2, 3, 4);
    expect(
      const ScanWindow(
        placement: ScanPlacement.fixed,
        rect: fixed,
      ).boundsIn(size),
      fixed,
    );
    const g = PreviewGeometry(imageWidth: 40, imageHeight: 20, rotation: 90);
    expect(g.upright, const Size(20, 40));
    expect(
      g,
      const PreviewGeometry(imageWidth: 40, imageHeight: 20, rotation: 90),
    );
    expect(
      g.hashCode,
      isNot(const PreviewGeometry(imageWidth: 40, imageHeight: 20).hashCode),
    );
    final view = g.viewport(const Size(20, 40));
    expect(windowCrop(const Rect.fromLTWH(-50, -50, 10, 10), view), isNull);
    expect(
      windowCrop(const Rect.fromLTWH(0, 0, 20, 40), view),
      const QrRect(0, 0, 40, 20),
    );
    expect(const SourceFailed('x').toString(), 'SourceFailed(x)');
  });

  test('constructors also run outside constant contexts', () {
    final made = <Object Function()>[
      CameraRestricted.new,
      CameraMissing.new,
      CameraPermissionDenied.new,
      Pulse.new,
      PreviewGeometry.new.call(imageWidth: 1, imageHeight: 1).toString,
    ];
    expect(made.map((f) => f()).toList(), hasLength(5));
  });
}
