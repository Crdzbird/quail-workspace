import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import '../helpers/capture.dart';

void main() {
  final code = const QrEncoder().encode('shape');

  testWidgets('the background follows the outline unless asked not to', (
    tester,
  ) async {
    Future<int> corner(QrBackgroundShape shape) async {
      await tester.pumpWidget(
        frame(
          ColoredBox(
            color: const Color(0xFF000000),
            child: QuailCode(
              data: 'shape',
              style: const QrStyle(silhouette: QrSilhouette.circle),
              background: QuailBackground(shape: shape),
            ),
          ),
        ),
      );
      final shot = (await tester.runAsync(() => captureGray(tester)))!;
      return shot.gray[2 * shot.width + 2];
    }

    expect(await corner(QrBackgroundShape.outline), lessThan(30));
    expect(await corner(QrBackgroundShape.rectangle), greaterThan(225));
    expect(
      const QuailBackground(shape: QrBackgroundShape.rectangle),
      isNot(const QuailBackground()),
    );
  });

  test('any Flutter path becomes a custom outline', () {
    final oval = silhouetteFromPath(
      Path()..addOval(const Rect.fromLTWH(10, 20, 100, 50)),
      samples: 64,
    );
    expect(oval.kind, SilhouetteKind.polygon);
    expect(oval.points, hasLength(128));
  });

  test('paths without a contour are refused', () {
    expect(() => silhouetteFromPath(Path()), throwsArgumentError);
    final g = QrRenderer(
      style: QrStyle(
        silhouette: silhouetteFromPath(
          Path()..addOval(const Rect.fromLTWH(0, 0, 40, 40)),
          samples: 8,
        ),
      ),
    ).geometry(code);
    expect(g.outline, isNotNull);
  });

  test('scan windows take a code outline', () {
    const bounds = Rect.fromLTWH(100, 100, 200, 200);
    final circle = const QrRenderer(
      style: QrStyle(silhouette: QrSilhouette.circle, outerPadding: 2),
    ).geometry(code);
    final path = WindowShape.fromOutline(circle).build(bounds);
    expect(path.getBounds().left, closeTo(100, 1));
    expect(path.getBounds().width, closeTo(200, 1));
    expect(path.contains(bounds.center), isTrue);
    expect(path.contains(bounds.topLeft + const Offset(4, 4)), isFalse);
    final square = const QrRenderer().geometry(code);
    expect(
      identical(WindowShape.fromOutline(square), WindowShape.rect),
      isTrue,
    );
  });
}
