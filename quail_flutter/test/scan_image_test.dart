import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

void main() {
  testWidgets('codes are read from encoded image bytes', (tester) async {
    final frame = await tester.runAsync(() async {
      final png = await codePng(
        const QuailCode(data: 'from the clipboard'),
        size: 300,
      );
      return await scanImage(png);
    });
    expect(frame!.results.single.text, 'from the clipboard');
  });
}
