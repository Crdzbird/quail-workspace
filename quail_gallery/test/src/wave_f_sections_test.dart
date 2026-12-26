import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/sections_wave_f.dart';

void main() {
  testWidgets('the wave F sections build and their demos run', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: Column(children: waveFSections())),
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

    expect(find.text('47. Craft patterns'), findsOneWidget);
    await press('Read the built plans');
    expect(
      find.textContaining('Cross-stitch: https://example.com/craft'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Bricks: https://example.com/craft'),
      findsOneWidget,
    );
    expect(find.text('48. Colour-in codes'), findsOneWidget);
    await press('Check the coloured page');
    expect(
      find.textContaining('3 cells still to colour: (23, 9)'),
      findsOneWidget,
    );
    expect(find.text('58. Tiling patterns'), findsOneWidget);
    await press('Read random crops');
    expect(find.textContaining('10 turned crops'), findsOneWidget);
    expect(find.textContaining('none'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
