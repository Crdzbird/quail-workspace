import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/patterns/pattern_mix_page.dart';
import 'package:quail_gallery/src/patterns/patterns_page.dart';
import 'package:quail_gallery/src/showcase/decoration_page.dart';

Future<void> _pump(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(2400, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: page)));
  await tester.pump();
}

void main() {
  testWidgets('the patterns page shows every style and option', (tester) async {
    await _pump(tester, patternsPage());
    for (final text in [
      'spiral',
      'halftone',
      'opArt 1/2',
      'waveLines dark 0.8',
      'mandala light 0.0',
      'rosette patterned finders',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the pattern mix page combines patterns with the rest', (
    tester,
  ) async {
    await _pump(tester, patternMixPage());
    for (final text in [
      'rosette, heart',
      'spiral, rabbit figure',
      'halftone, rings band 8',
      'spiral, diamond eyes',
      'halftone, palette of 4',
      'spiral, logo',
      'everything',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the decoration page shows rings and palettes', (tester) async {
    await _pump(tester, decorationPage());
    for (final text in [
      'rings, band 12',
      'heart',
      'scale 0.5',
      'palette of 8',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(tester.takeException(), isNull);
  });
}
