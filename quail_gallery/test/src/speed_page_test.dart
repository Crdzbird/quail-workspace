import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/app/gallery_app.dart';
import 'package:quail_gallery/src/speed/speed_page.dart';
import 'package:quail_gallery/src/speed/speed_result.dart';
import 'package:quail_gallery/src/speed/speed_tasks.dart';

void main() {
  testWidgets('the gallery opens on codes and has a speed tab', (tester) async {
    await tester.pumpWidget(const GalleryApp());
    expect(find.byType(QuailCode), findsWidgets);
    expect(find.text('Speed'), findsOneWidget);
  });

  testWidgets('the speed page times every task', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Material(child: SpeedPage(budget: Duration.zero)),
      ),
    );
    final again = find.text('Run again');
    for (var i = 0; i < 50 && again.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
    }
    expect(find.byKey(Key(speedTasks().keys.first)), findsOneWidget);
  });

  test('labels use the unit that reads best', () {
    expect(speedLabel(14.26), equals('14.3 us'));
    expect(speedLabel(999), equals('999 us'));
    expect(speedLabel(1500), equals('1.5 ms'));
  });
}
