import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/testing.dart';

import 'scanner_support.dart';

const _g = PreviewGeometry(imageWidth: 320, imageHeight: 240);

Future<ScannerController> _show(
  WidgetTester tester,
  Locale locale, {
  ScannerStrings? s,
}) async {
  final c = ScannerController(
    source: FakeFrameSource(_g, failure: const CameraPermissionDenied()),
  );
  await tester.pumpWidget(
    Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: QuailScanner(controller: c, strings: s),
      ),
    ),
  );
  await pumpUntil(tester, () => c.state.value is! ScannerStarting);
  return c;
}

void main() {
  test('each built-in language has every line', () {
    for (final code in ['en', 'es', 'fr', 'de', 'pt', 'it']) {
      final s = ScannerStrings.forLocale(Locale(code));
      expect(s.tryAgain, isNotEmpty, reason: code);
      for (final hint in ScanHint.values) {
        expect(s.hints.of(hint), isNotEmpty, reason: '$code $hint');
      }
    }
    expect(ScannerStrings.forLocale(const Locale('es')).tryAgain, 'Reintentar');
    expect(ScannerStrings.forLocale(const Locale('ja')).tryAgain, 'Try again');
    expect(ScannerStrings.forLocale(null).hints.moveCloser, 'Move closer');
  });

  testWidgets('the scanner speaks the app language', (tester) async {
    final c = await _show(tester, const Locale('es'));
    expect(
      find.text('Se necesita acceso a la cámara para escanear códigos.'),
      findsOneWidget,
    );
    expect(find.text('Reintentar'), findsOneWidget);
    await disposeWhilePumping(tester, c);
  });

  testWidgets('apps override any line', (tester) async {
    final c = await _show(
      tester,
      const Locale('de'),
      s: const ScannerStrings(tryAgain: 'Retry now'),
    );
    expect(find.text('Retry now'), findsOneWidget);
    expect(find.text('Camera access is needed to scan codes.'), findsOneWidget);
    await disposeWhilePumping(tester, c);
  });
}
