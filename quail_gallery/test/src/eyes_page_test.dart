import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/eyes/eyes_page.dart';

void main() {
  testWidgets('the eyes page shows every new shape, leaf and mix', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(2400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: eyesPage())));
    await tester.pump();
    for (final text in [
      'squircle / squircle',
      'square / petals',
      'dotted / circle',
      'leaf 3.5 / leaf 1',
      'leaf 2.5, not mirrored',
      'dotted frames, halftone, rings',
      'petals, liquid modules, gradient',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(tester.takeException(), isNull);
  });
}
