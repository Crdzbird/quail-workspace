import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/sections_wave_i.dart';

void main() {
  testWidgets('the final round sections 51 to 53 build', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: Column(children: waveISections())),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('51. Shared-secret codes'), findsOneWidget);
    expect(find.textContaining('reveal nothing'), findsWidgets);
    for (final i in [5, 2, 4]) {
      await tester.ensureVisible(find.text('Share $i of 5'));
      await tester.tap(find.text('Share $i of 5'));
      await tester.pump();
    }
    expect(find.textContaining('Restored from 3: Safe 3'), findsOneWidget);
    await tester.tap(find.text('Share 2 of 5'));
    await tester.pump();
    expect(find.textContaining('2 of 3 picked'), findsOneWidget);
  });
}
