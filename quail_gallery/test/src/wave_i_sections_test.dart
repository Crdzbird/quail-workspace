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
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('52. Overlay codes'), findsOneWidget);
    expect(find.text('share 1: nothing reads'), findsOneWidget);
    expect(
      find.text('stacked: reads https://pub.dev/packages/quail'),
      findsOne,
    );
    expect(find.text('half a subpixel off: nothing reads'), findsOneWidget);
    expect(find.textContaining('51. Shared-secret codes'), findsOneWidget);
    expect(find.textContaining('reveal nothing'), findsWidgets);
    expect(find.textContaining('53. Invisible screen codes'), findsOneWidget);
    await tester.ensureVisible(find.text('Simulate a camera'));
    await tester.tap(find.text('Simulate a camera'));
    await tester.pump();
    expect(find.textContaining('0 levels of residue'), findsOneWidget);
    expect(find.textContaining('90 Hz screen, reads: https://pub'), findsOne);
    expect(find.textContaining('120 Hz screen, reads: nothing'), findsOne);
    await tester.tap(find.text('Start flicker'));
    await tester.pump(const Duration(microseconds: 8333));
    await tester.pump(const Duration(microseconds: 8333));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Stop flicker'));
    await tester.pump();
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
