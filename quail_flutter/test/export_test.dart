import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

const QuailCode _gradient = QuailCode(
  data: 'https://example.com/export',
  brushes: QuailBrushes(
    foreground: LinearGradientBrush(
      colors: [Color(0xFF0B1F3A), Color(0xFF7B1F99), Color(0xFF0E3B2E)],
    ),
  ),
  background: QuailBackground(cornerRadius: 2),
);

void main() {
  testWidgets('SVG carries gradients and the logo', (tester) async {
    final logo = QuailCode(
      data: 'https://example.com/export',
      logo: QuailLogo.forContent('https://example.com'),
      brushes: const QuailBrushes(
        foreground: RadialGradientBrush(
          colors: [Color(0xFF7A1F3D), Color(0xFF0E3B2E)],
        ),
      ),
    );
    final (plain, withLogo) = (await tester.runAsync(
      () async => (
        await codeSvg(_gradient, title: 'A & B'),
        await codeSvg(logo, widthPx: 300),
      ),
    ))!;
    expect(plain, startsWith('<svg xmlns="http://www.w3.org/2000/svg"'));
    expect(plain, endsWith('</svg>'));
    expect(plain, contains('<title>A &amp; B</title>'));
    expect('<stop '.allMatches(plain), hasLength(3));
    expect(plain, contains('fill="url(#q1)"'));
    expect('<linearGradient'.allMatches(plain), hasLength(1));
    expect(withLogo, contains('<radialGradient'));
    expect(withLogo, contains('data:image/png;base64,'));
    expect(withLogo, contains('mask="url(#qtint)"'));
    expect(withLogo, contains(' width="300"'));
  });

  testWidgets('PDF objects sit where the table says', (tester) async {
    final pdf = (await tester.runAsync(() => codePdf(_gradient, title: 'Q')))!;
    final text = latin1.decode(pdf);
    expect(text, startsWith('%PDF-1.4'));
    expect(text.trimRight(), endsWith('%%EOF'));
    expect(text, contains('/ShadingType 2'));
    expect(text, contains('/FunctionType 3'));
    final xref = int.parse(
      RegExp(r'startxref\n(\d+)').firstMatch(text)!.group(1)!,
    );
    expect(text.substring(xref, xref + 4), 'xref');
    final rows = RegExp(r'(\d{10}) 00000 n')
        .allMatches(text.substring(xref))
        .map((m) => int.parse(m.group(1)!));
    var n = 1;
    for (final offset in rows) {
      expect(text.substring(offset, offset + '$n 0 obj'.length), '$n 0 obj');
      n++;
    }
    expect(n, greaterThan(5));
  });
}
