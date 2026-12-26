import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/widget/quail_code_state.dart';

import 'helpers/capture.dart';

const _data = 'https://example.com/label';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pump();
  }
}

void main() {
  test('a label is as tall as its text and tinted by default', () {
    final label = QuailLogo.text('SCAN ME');
    expect(label.spec.share, 0.4);
    expect(label.spec.height, inExclusiveRange(0.1, 0.6));
    expect(label.tint, isTrue);
    expect(label.image, isA<TextImage>());
    expect(
      label.image,
      TextImage('SCAN ME', style: (label.image as TextImage).style),
    );
    expect(QuailLogo.text('SCAN ME', tint: false).tint, isFalse);
  });

  testWidgets('words carved into a code keep it readable', (tester) async {
    await tester.pumpWidget(
      frame(
        QuailCode(
          data: _data,
          brushes: const QuailBrushes(
            foreground: SolidBrush(Color(0xFF22303C)),
          ),
          logo: QuailLogo.text('SCAN ME', share: 0.45),
        ),
        size: 360,
      ),
    );
    await _settle(tester);
    final state = tester.state<QuailCodeState>(find.byType(QuailCode));
    expect(state.artwork.cells, isNotNull);
    expect(state.memo.scene!.hidden, isNotNull);
    expect(await decodeCapture(tester), _data);
  });
}
