import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/lab/lab_colours.dart';
import 'package:quail_gallery/src/lab/lab_model.dart';
import 'package:quail_gallery/src/lab/lab_snippet.dart';
import 'package:quail_gallery/src/lab/pattern_lab.dart';

void main() {
  test('the snippet starts from the defaults', () {
    final snippet = labSnippet(LabModel(), 'x');
    expect(
      snippet,
      contains('pattern: QrPattern(style: QrPatternStyle.spiral)'),
    );
    expect(snippet, contains('silhouette: QrSilhouette.circle'));
    expect(snippet, contains('radii: CornerRadii(topLeft: 1.50'));
    expect(snippet, isNot(contains('logo')));
  });

  test('the snippet names every setting that is not a default', () {
    final m = LabModel()
      ..style = QrPatternStyle.halftone
      ..pitch = 0.5
      ..dark = 0.9
      ..patternedFinders = true
      ..outline = 'hexagon'
      ..decoration = DecorationPattern.rings
      ..ringBand = 8
      ..colours = LabColours.palette
      ..logo = true;
    final snippet = labSnippet(m, 'x');
    for (final part in [
      'pitch: 0.50',
      'dark: 0.90',
      'patternedFinders: true',
      'QrSilhouette.polygon(6)',
      'ringBand: 8',
      'paletteSize: 4',
      'QuailLogo',
    ]) {
      expect(snippet, contains(part));
    }
    m.dispose();
  });

  test('module shapes leave the pattern out', () {
    final m = LabModel()..style = null;
    expect(labSnippet(m, 'x'), isNot(contains('QrPattern')));
    m.dispose();
  });

  testWidgets('the lab redraws when a control changes', (tester) async {
    tester.view.physicalSize = const Size(1600, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: PatternLab())),
    );
    expect(find.textContaining('QrPatternStyle.spiral'), findsOneWidget);
    await tester.tap(find.byKey(const Key('lab pattern')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('halftone').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('QrPatternStyle.halftone'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
