import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail/quail.dart';
import 'package:quail_gallery/src/patterns/pattern_mix_page.dart';
import 'package:quail_gallery/src/recipes/recipes_page.dart';

Future<String?> _decode(WidgetTester tester) async {
  final boundary = tester.renderObject(
    find.byKey(const Key('recipe')),
  ) as RenderRepaintBoundary;
  final image = await boundary.toImage();
  final rgba = (await image.toByteData())!.buffer.asUint8List();
  final gray = Uint8List(image.width * image.height);
  for (var i = 0; i < gray.length; i++) {
    gray[i] =
        (rgba[4 * i] * 299 + rgba[4 * i + 1] * 587 + rgba[4 * i + 2] * 114) ~/
        1000;
  }
  final scan = decodeFrame(
    FrameView(pixels: gray, width: image.width, height: image.height),
  );
  return scan.results.where((r) => r.isValid).firstOrNull?.text;
}

void main() {
  final codes = [...recipes(), ('everything at once', allTogether())];
  for (final (index, (name, code)) in codes.indexed) {
    testWidgets('the $name recipe paints a code that decodes', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: RepaintBoundary(
              key: const Key('recipe'),
              child: SizedBox(width: 400, height: 400, child: code),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      final text = await tester.runAsync(() => _decode(tester));
      expect(text, codes[index].$2.data);
    });
  }
}
