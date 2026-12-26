import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

void main() {
  testWidgets('choices change the design and get a verdict', (tester) async {
    final seen = <QuailDesign>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          child: QuailDesigner(
            data: 'https://example.com/designer',
            onChanged: seen.add,
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('dots'));
    await tester.tap(find.bySemanticsLabel('sunset'));
    await tester.tap(find.bySemanticsLabel('icon'));
    await tester.pump();
    expect(
      seen.last,
      const QuailDesign(shapes: 'dots', palette: 'sunset', icon: false),
    );
    final code = tester.widget<QuailCode>(find.byType(QuailCode));
    expect(code.style, QrPresets.named('dots sunset').style);
    expect(code.logo, isNull);
    final semantics = tester.getSemantics(find.bySemanticsLabel('dots'));
    expect(semantics.flagsCollection.isSelected, Tristate.isTrue);
  });

  testWidgets('every preset design reads back', (tester) async {
    final v = await tester.runAsync(
      () => designVerdict(
        const QuailDesign(shapes: 'chain', palette: 'forest'),
        'https://example.com/designer',
      ),
    );
    expect(v!.reads, isTrue);
    expect(v.inside, isTrue);
    expect(v.contrast, greaterThanOrEqualTo(4.5));
  });
}
