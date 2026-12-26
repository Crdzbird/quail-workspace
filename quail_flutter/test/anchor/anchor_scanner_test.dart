import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/testing.dart';

import '../scanner/scanner_support.dart';
import 'anchor_support.dart';

void main() {
  testWidgets('follows a code the scanner reads', (tester) async {
    const geometry = PreviewGeometry(imageWidth: 320, imageHeight: 240);
    final source = FakeFrameSource(geometry);
    final c = ScannerController(source: source);
    await tester.runAsync(c.start);
    await tester.pumpWidget(
      Center(
        child: SizedBox(
          width: 320,
          height: 240,
          child: QuailAnchor.of(
            c,
            fit: QrFit.fill,
            child: const SizedBox.expand(key: pinned),
          ),
        ),
      ),
    );
    await pumpUntil(tester, () {
      source.push(codeFrame('anchor', x: 60, y: 50));
      return find.byKey(pinned).evaluate().isNotEmpty;
    });
    final o = anchorOrigin(tester);
    expect(tester.getTopLeft(find.byKey(pinned)) - o, const Offset(76, 66));
    await tester.runAsync(c.dispose);
  });
}
