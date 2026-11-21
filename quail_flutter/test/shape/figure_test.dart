import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import '../helpers/capture.dart';

const _data = 'https://example.com/figure';

/// A rabbit drawn from four overlapping ovals: body, head and two ears.
Path _rabbit() => Path()
  ..addOval(const Rect.fromLTWH(0, 40, 80, 60))
  ..addOval(const Rect.fromLTWH(55, 25, 35, 30))
  ..addOval(const Rect.fromLTWH(58, 0, 9, 34))
  ..addOval(const Rect.fromLTWH(70, 0, 9, 34));

void main() {
  test('a figure from overlapping parts becomes one outline', () {
    final rabbit = silhouetteFromPath(_rabbit());
    expect(rabbit.placement, SilhouettePlacement.widest);
    expect(rabbit.points.length, 2 * 256);
  });

  test('the code sits at the widest spot, off centre', () {
    final code = const QrEncoder().encode(_data);
    final style = QrStyle(
      silhouette: silhouetteFromPath(_rabbit()),
      silhouetteFit: SilhouetteFit.seamless,
    );
    final placed = QrRenderer(style: style).geometry(code);
    expect(placed.symbol, isNotNull);
    final centred = QrRenderer(
      style: QrStyle(
        silhouette: style.silhouette.withPlacement(SilhouettePlacement.centre),
        silhouetteFit: SilhouetteFit.seamless,
      ),
    ).geometry(code);
    expect(placed.width, lessThan(centred.width));
  });

  testWidgets('a seamless rabbit paints and reads back', (tester) async {
    await tester.pumpWidget(
      frame(
        QuailCode(
          data: _data,
          style: QrStyle(
            silhouette: silhouetteFromPath(_rabbit()),
            silhouetteFit: SilhouetteFit.seamless,
            data: const ModuleStyle(shape: ModuleShape.circle, scale: 0.9),
          ),
        ),
      ),
    );
    expect(await decodeCapture(tester), _data);
  });
}
