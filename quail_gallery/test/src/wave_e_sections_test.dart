import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/sections_wave_e.dart';

void main() {
  testWidgets('the wave E sections build and their demos run', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: Column(children: waveESections())),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    Future<void> press(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pump();
      await tester.tap(find.text(label));
      await tester.pump();
    }

    expect(find.text('43. Data streams'), findsOneWidget);
    await press('Simulate a camera, 30% of frames lost');
    expect(find.textContaining('the file is identical'), findsOneWidget);
    await press('Read the three layers');
    expect(find.textContaining('Layer three: hidden'), findsOneWidget);
    expect(
      find.textContaining('a grey scanner reads: https://pub.dev'),
      findsOneWidget,
    );
    await press('Read the hidden watermark');
    expect(find.textContaining('finds the watermark "quail"'), findsOneWidget);
    await press('Send the file');
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(QuailDataStream), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
