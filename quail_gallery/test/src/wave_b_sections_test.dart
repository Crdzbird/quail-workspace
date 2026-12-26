import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/sections_wave_b.dart';

void main() {
  testWidgets('the second wave sections build', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ListView(children: waveBSections())),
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
  });
}
