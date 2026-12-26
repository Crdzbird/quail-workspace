import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail/internal.dart';
import 'package:quail_flutter/quail_flutter.dart';

import '../helpers/capture.dart';
import 'overlay_support.dart';

void main() {
  const fits = {
    QrFit.contain: BoxFit.contain,
    QrFit.cover: BoxFit.cover,
    QrFit.fill: BoxFit.fill,
  };
  for (final rotation in [0, 90, 180, 270]) {
    for (final mirrored in [false, true]) {
      for (final MapEntry(key: fit, value: boxFit) in fits.entries) {
        testWidgets(
          'corners align: $rotation deg, mirrored $mirrored, ${fit.name}',
          (tester) async {
            final (pixels, sw, sh) = sensor(upright(), rotation);
            final scan = decodeFrame(
              FrameView(
                pixels: pixels,
                width: sw,
                height: sh,
                rotation: rotation,
              ),
            );
            final corners = scan.results.single.corners;
            final image = (await tester.runAsync(
              () => grayImage(pixels, sw, sh),
            ))!;
            final view = QrViewport(
              imageWidth: sw,
              imageHeight: sh,
              viewWidth: 300,
              viewHeight: 300,
              rotation: rotation,
              mirrored: mirrored,
              fit: fit,
            );
            await tester.pumpWidget(
              frame(
                ClipRect(
                  child: FittedBox(
                    fit: boxFit,
                    child: Transform.flip(
                      flipX: mirrored,
                      child: RotatedBox(
                        quarterTurns: rotation ~/ 90,
                        child: RawImage(image: image),
                      ),
                    ),
                  ),
                ),
              ),
            );
            final shot = (await tester.runAsync(() => captureGray(tester)))!;
            final h = QrHomography.fromCorners(corners);
            int at(double u, double v) {
              final p = h.map(u, v);
              final q = view.toView(p.x, p.y);
              return shot.gray[q.y.round().clamp(0, 299) * shot.width +
                  q.x.round().clamp(0, 299)];
            }

            final n = scan.results.single.info.version! * 4 + 17;
            expect(
              at(3.5 / n, 3.5 / n),
              lessThan(100),
              reason: 'finder centre',
            );
            expect(
              at((n - 3.5) / n, 3.5 / n),
              lessThan(100),
              reason: 'top right finder',
            );
            expect(at(7.5 / n, 7.5 / n), greaterThan(150), reason: 'separator');
          },
        );
      }
    }
  }
}
