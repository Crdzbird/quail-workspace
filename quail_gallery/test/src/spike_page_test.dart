import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/app/gallery_app.dart';
import 'package:quail_gallery/src/spike/spike_page.dart';

void main() {
  testWidgets('shows the shape matrix first', (tester) async {
    await tester.pumpWidget(const GalleryApp());
    expect(find.byType(QuailCode), findsWidgets);
    expect(find.text('Spike'), findsOneWidget);
  });

  testWidgets('decodes the fixture through the native library', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SpikePage()));
    final decoded = find.textContaining('decoded: quail m0 spike');
    for (var i = 0; i < 20 && decoded.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
    }
    expect(decoded, findsOneWidget);
  });
}
