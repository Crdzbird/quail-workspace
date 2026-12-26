import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/sections_wave_g.dart';

void main() {
  testWidgets('the final round sections build', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: Column(children: waveGSections())),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('49. Paper backup'), findsOneWidget);
    expect(find.text('page 3, parity'), findsOneWidget);
    await tester.tap(find.text('Lose page 2 and restore from the rest'));
    await tester.pumpAndSettle();
    expect(find.textContaining('file is identical'), findsOneWidget);
  });
}
