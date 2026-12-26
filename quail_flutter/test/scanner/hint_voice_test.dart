import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/scanner/hint_voice.dart';

Future<List<String>> _spoken(
  WidgetTester tester, {
  required bool screenReader,
  ScannerFeedback feedback = const ScannerFeedback(),
  Locale locale = const Locale('en'),
}) async {
  final said = <String>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final data = (message! as Map)['data'] as Map;
      said.add(data['message'] as String);
      return null;
    },
  );
  late BuildContext ctx;
  await tester.pumpWidget(
    Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: MediaQuery(
        data: MediaQueryData(accessibleNavigation: screenReader),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    ),
  );
  final hints = ValueNotifier<Set<ScanHint>>(const {});
  final voice = HintVoice(hints, () => ctx, () => feedback);
  hints
    ..value = const {ScanHint.moveCloser}
    ..value = const {ScanHint.moveCloser, ScanHint.moreLight};
  await tester.pump();
  voice.dispose();
  return said;
}

void main() {
  testWidgets('a screen reader hears new hints, once per quiet', (t) async {
    expect(await _spoken(t, screenReader: true), ['Move closer']);
  });

  testWidgets('hints are spoken in the scanner language', (t) async {
    expect(await _spoken(t, screenReader: true, locale: const Locale('es')), [
      'Acércate',
    ]);
  });

  testWidgets('silent without a screen reader unless asked', (t) async {
    expect(await _spoken(t, screenReader: false), isEmpty);
    expect(
      await _spoken(
        t,
        screenReader: false,
        feedback: const ScannerFeedback(speakHints: true),
      ),
      ['Move closer'],
    );
    expect(
      await _spoken(
        t,
        screenReader: true,
        feedback: const ScannerFeedback(speakHints: false),
      ),
      isEmpty,
    );
  });
}
