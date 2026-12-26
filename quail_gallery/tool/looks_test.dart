import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_gallery/src/recipes/recipes_page.dart';

/// Paints the recipes side by side for the READMEs:
/// `flutter test tool/looks_test.dart` writes `brand/looks.png`.
void main() {
  testWidgets('the recipes in a row', (tester) async {
    tester.view.physicalSize = const Size(1600, 336);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: const Key('looks'),
          child: ColoredBox(
            color: const Color(0xFFF7EFE2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final (_, code) in recipes())
                  SizedBox(width: 288, height: 288, child: code),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      for (final image in tester.widgetList<Image>(find.byType(Image))) {
        await precacheImage(image.image, tester.element(find.byType(Row)));
      }
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('looks')),
      );
      final image = await boundary.toImage();
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('../brand/looks.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}
