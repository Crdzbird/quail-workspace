import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/sections_wave_a.dart';

void main() {
  testWidgets('the second wave sections build', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: Column(children: waveASections())),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('32. Eco codes'), findsOneWidget);
    expect(find.textContaining('33. Fingerprint art'), findsOneWidget);
    expect(find.textContaining('34. Tactile codes'), findsOneWidget);
  });
}
