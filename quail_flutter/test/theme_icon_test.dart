import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/widget/code_painter.dart';

import 'helpers/capture.dart';

const _blue = Color(0xFF3D7BFD);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pump();
  }
}

CodePainter _painter(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((p) => p.painter)
    .whereType<CodePainter>()
    .single;

void main() {
  test('light surfaces carry the code, dark ones get a light plate', () {
    final light = QuailThemeData.fromColors(
      primary: const Color(0xFF90CAF9),
      surface: const Color(0xFFFFFFFF),
    );
    final fg = light.brushes.foreground.colors.single;
    expect(
      contrastRatio(fg, const Color(0xFFFFFFFF)),
      greaterThanOrEqualTo(4.5),
    );
    expect(light.background.cornerRadius, 0);
    final dark = QuailThemeData.fromColors(
      primary: _blue,
      surface: const Color(0xFF121212),
    );
    final plate = dark.background.brush.colors.single;
    expect(plate.computeLuminance(), greaterThan(0.8));
    expect(dark.background.cornerRadius, 2);
    expect(
      contrastRatio(dark.brushes.foreground.colors.single, plate),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('codes take the theme unless they set their own', (tester) async {
    final theme = QuailThemeData.fromColors(
      primary: _blue,
      surface: const Color(0xFF121212),
    );
    await tester.pumpWidget(
      frame(
        QuailTheme(
          data: theme,
          child: const QuailCode(data: 'themed'),
        ),
      ),
    );
    expect(_painter(tester).brushes, theme.brushes);
    const own = QuailBrushes(foreground: SolidBrush(Color(0xFF00FF00)));
    await tester.pumpWidget(
      frame(
        QuailTheme(
          data: theme,
          child: const QuailCode(data: 'themed', brushes: own),
        ),
      ),
    );
    expect(_painter(tester).brushes, own);
  });

  test('payloads pick their icon', () {
    expect(QrIcon.forContent('https://example.com'), QrIcon.link);
    expect(QrIcon.forContent('WIFI:T:WPA;S:a;P:b;;'), QrIcon.wifi);
    expect(QrIcon.forContent('mailto:a@b.com'), QrIcon.mail);
    expect(QrIcon.forContent('tel:+15550100'), QrIcon.phone);
    expect(QrIcon.forContent('geo:41.39,2.17'), QrIcon.location);
    expect(QrIcon.forContent('just words'), isNull);
    expect(QuailLogo.forContent('just words'), isNull);
    expect(QuailLogo.forContent('WIFI:T:WPA;S:a;P:b;;')!.tint, isTrue);
  });

  testWidgets('an icon code reads back', (tester) async {
    const data = 'WIFI:T:WPA;S:quail;P:hello;;';
    await tester.pumpWidget(
      frame(QuailCode(data: data, logo: QuailLogo.forContent(data)), size: 360),
    );
    await _settle(tester);
    expect(await decodeCapture(tester), data);
  });
}
