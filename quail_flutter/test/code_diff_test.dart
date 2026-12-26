import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

QrCode _menu(String text) => const QrEncoder(
  options: EncodeOptions(minVersion: 4, maxVersion: 4, mask: 2),
).encode(text);

void main() {
  testWidgets('the diff view highlights the changes and still reads', (
    tester,
  ) async {
    final before = _menu('https://example.com/menu/v1');
    final after = _menu('https://example.com/menu/v2');
    final diff = QrCodeDiff.of(before, after);
    await tester.pumpWidget(
      frame(QuailCodeDiff(code: after, changed: diff.changed), size: 370),
    );
    expect(await decodeCapture(tester), 'https://example.com/menu/v2');
    final capture = (await tester.runAsync(() => captureGray(tester)))!;
    int at(int x, int y) =>
        capture.gray[((y + 2.5) * 10).floor() * capture.width +
            ((x + 2.5) * 10).floor()];
    for (final m in diff.changed) {
      final gray = at(m.x, m.y);
      expect(
        gray,
        after.isDark(m.x, m.y)
            ? inInclusiveRange(60, 110)
            : inInclusiveRange(170, 210),
      );
    }
    expect(at(0, 0), 0);
    expect(at(1, 1), 255);
  });
}
