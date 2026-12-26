import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/doctor_photos.dart';
import 'package:quail_gallery/src/features/sections_wave_d.dart';

void main() {
  testWidgets('the wave D sections build', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: Column(children: waveDSections())),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('39. Scan doctor'), findsOneWidget);
    expect(find.textContaining('Healthy'), findsOneWidget);
    expect(find.textContaining('40. Anchored overlays'), findsOneWidget);
    expect(find.text('Pinned'), findsOneWidget);
  });

  test('the doctor demo photos are diagnosed as named', () {
    final tops = {
      for (final MapEntry(:key, :value) in doctorPhotos().entries)
        key: diagnoseScan(value).top?.problem,
    };
    expect(tops, {
      'clean': null,
      'in dim light': QrProblem.dim,
      'light on dark': QrProblem.inverted,
      'mirrored': QrProblem.mirrored,
      'far away': QrProblem.tooSmall,
      'scratched': QrProblem.damaged,
    });
  });
}
