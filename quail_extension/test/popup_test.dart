import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_extension/src/popup_options.dart';
import 'package:quail_extension/src/popup_page.dart';
import 'package:quail_extension/src/svg_of.dart';
import 'package:quail_flutter/quail_flutter.dart';

const _url = 'https://example.com/extension';

void main() {
  test('pins by name become randomizer options', () {
    final o = popupOptions(
      scannable: false,
      modules: 'chain',
      outline: 'heart',
      colours: 'palette',
    );
    expect(o.safety, QrRandomSafety.anything);
    expect(o.moduleShapes, [ModuleShape.chain]);
    expect(o.outlines, [QrSilhouette.heart]);
    expect(o.colors.modes, [QrFillMode.palette]);
    expect(popupOptions(scannable: true).moduleShapes, isNull);
  });

  test('the SVG uses the look colours', () {
    final look = _url.randomLook(
      seed: 5,
      options: const QrRandomOptions(
        colors: QrRandomColors(modes: [QrFillMode.palette]),
      ),
    );
    final svg = svgOf(_url, look);
    String hex(QrColor c) =>
        '#${(c.argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    expect(svg, contains(hex(look.colors.background)));
    for (final f in look.colors.fills) {
      expect(svg, contains(hex(f)));
    }
    expect(svg, contains('<title>$_url</title>'));
  });

  test('the SVG of a gradient look keeps its gradient', () {
    final look = _url.randomLook(
      seed: 5,
      options: const QrRandomOptions(
        colors: QrRandomColors(modes: [QrFillMode.linearGradient]),
      ),
    );
    final svg = svgOf(_url, look);
    String hex(QrColor c) =>
        '#${(c.argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    expect(svg, contains('<linearGradient '));
    for (final f in look.colors.fills) {
      expect(svg, contains('stop-color="${hex(f)}"'));
    }
  });

  testWidgets('the popup shows a look for the address and re-rolls', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PopupPage(url: () async => _url)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(_url), findsOneWidget);
    expect(find.byType(QuailCode), findsOneWidget);
    final before = find.textContaining('seed ').evaluate().first.widget as Text;
    await tester.tap(find.text('Re-roll'));
    await tester.pump();
    final after = find.textContaining('seed ').evaluate().first.widget as Text;
    expect(after.data, isNot(before.data));
  });
}
