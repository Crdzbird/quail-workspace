import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

void main() {
  testWidgets('a split part drawn as a symbol reads back', (tester) async {
    final codes = splitCodes('quail ' * 120, maxVersion: 5);
    await tester.pumpWidget(frame(QuailSymbol(code: codes.first), size: 360));
    expect(await decodeCapture(tester), startsWith('quail quail'));
    expect(codes.length, greaterThan(1));
  });
}
