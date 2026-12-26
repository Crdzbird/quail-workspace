import 'dart:convert';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

void main() {
  setUpAll(useCore);
  late final card = QrTestCard.standard();

  test('every cell has its own payload and fits its box on the page', () {
    expect(card.cells, hasLength(32));
    expect(card.cells.map((c) => c.payload).toSet(), hasLength(32));
    expect(QrTestCard.standard(shapes: false).cells, hasLength(24));
    for (final c in card.cells) {
      final box = card.boxOf(c);
      expect(29 * c.moduleMm, lessThanOrEqualTo(card.boxMm), reason: c.id);
      expect(box.x + card.boxMm, lessThanOrEqualTo(card.widthMm - 9));
      expect(box.y + card.boxMm + 6, lessThan(card.heightMm));
      expect(card.cellOf(c.payload), same(c));
    }
    expect(card.cellOf('QUAIL CARD X9'), isNull);
  });

  test('the mildest cell of every row reads as printed', () {
    for (final row in QrCardRow.values) {
      final c = card.cells.firstWhere((c) => c.row == row && c.column == 1);
      final read = decodeFrame(cardCellPrint(c)).results.firstOrNull;
      expect(read?.text, c.payload, reason: c.id);
      expect(read?.info.version, 1);
    }
  });

  test('the SVG and PDF carry every code, blur and caption', () {
    final svg = testCardSvg(card);
    expect(svg, contains('width="210.000mm" height="297.000mm"'));
    expect('<g fill="rgb('.allMatches(svg), hasLength(32));
    expect('<feGaussianBlur'.allMatches(svg), hasLength(7));
    expect(svg, contains('>0.15 mm</text>'));
    expect(svg, contains('>8%</text>'));
    expect(svg.codeUnits.every((u) => u < 128), isTrue);
    final pdf = latin1.decode(testCardPdf(card));
    expect(pdf, startsWith('%PDF-1.4'));
    expect(pdf, contains('/MediaBox [0 0 595.276 841.890]'));
    expect('/Subtype /Image'.allMatches(pdf), hasLength(7));
    expect(pdf, contains('(barsHorizontal) Tj'));
    expect(pdf, endsWith('%%EOF\n'));
  });

  test('limits are the last cell read before the first miss', () {
    String p(String id) => 'QUAIL CARD $id';
    final limits = QrCardLimits.of(card, [
      for (final id in ['S1', 'S2', 'S3', 'S5', 'C1', 'T1', 'T6']) p(id),
    ]);
    expect(limits.smallestModuleMm, 0.4);
    expect(limits.lowestContrast, 1);
    expect(limits.mostBlurMm, isNull);
    expect(limits.shapes, [ModuleShape.square, ModuleShape.circle]);
  });

  test('a worse phone reports larger, stronger and sharper limits', () {
    final phones = [QrCardPhone.good, QrCardPhone.fair, QrCardPhone.poor];
    final limits = [
      for (final phone in phones)
        QrCardLimits.of(card, scanTestCard(card, phone)),
    ];
    final [good, fair, poor] = limits;
    expect(good.smallestModuleMm, lessThan(fair.smallestModuleMm!));
    expect(fair.smallestModuleMm, lessThan(poor.smallestModuleMm!));
    expect(good.lowestContrast, lessThan(fair.lowestContrast!));
    expect(fair.lowestContrast, lessThan(poor.lowestContrast!));
    expect(good.mostBlurMm, greaterThanOrEqualTo(fair.mostBlurMm!));
    expect(fair.mostBlurMm, greaterThan(poor.mostBlurMm!));
    expect(good.shapes.length, greaterThan(fair.shapes.length));
    expect(fair.shapes.length, greaterThan(poor.shapes.length));
    expect(poor.shapes, contains(ModuleShape.square));
  });
}
