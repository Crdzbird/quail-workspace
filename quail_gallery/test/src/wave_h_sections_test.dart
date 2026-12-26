import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/sections_wave_h.dart';

void main() {
  testWidgets('the wave H sections build and their demos run', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: Column(children: waveHSections())),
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

    expect(find.text('50. Phone test card'), findsOneWidget);
    await press('Scan with a poor phone');
    expect(find.textContaining('A poor phone reads modules'), findsOneWidget);
    await press('Restore a clean code');
    expect(
      find.textContaining('original, module for module: yes'),
      findsOneWidget,
    );
    expect(find.byType(QuailXray), findsOneWidget);
    await press('mask');
    expect(find.text('version 36'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
