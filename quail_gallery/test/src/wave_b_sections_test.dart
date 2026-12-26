import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/sections_wave_b.dart';

void main() {
  testWidgets('the second wave sections build', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(children: waveBSections()),
            ),
          ),
        ),
      );
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await tester.pump();
    });
    expect(tester.takeException(), isNull);
    expect(find.textContaining('35. Compressed payloads'), findsOneWidget);
    expect(find.textContaining('identical'), findsWidgets);
    expect(find.textContaining('Ana scans it: opened'), findsOneWidget);
    expect(find.textContaining('changed: tampered'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      final label = i.isEven ? 'Ben scans Ana' : 'Ana scans Ben';
      await tester.ensureVisible(find.text(label));
      await tester.runAsync(() async {
        await tester.tap(find.text(label));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
    }
    expect(find.textContaining('The digits match'), findsOneWidget);
    expect(find.text('shows: done'), findsNWidgets(2));
  });
}
