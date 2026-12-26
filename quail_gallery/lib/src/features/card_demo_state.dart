import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/card_demo.dart';
import 'package:quail_gallery/src/features/card_views.dart';

const Map<String, QrCardPhone> _phones = {
  'good': QrCardPhone.good,
  'fair': QrCardPhone.fair,
  'poor': QrCardPhone.poor,
};

String _report(String name, QrCardLimits l) {
  String mm(double? v) => v == null ? 'none' : '${v.toStringAsFixed(2)} mm';
  final contrast = l.lowestContrast;
  return 'A $name phone reads modules down to ${mm(l.smallestModuleMm)}, '
      'contrast down to '
      '${contrast == null ? 'none' : '${(contrast * 100).round()}%'}, '
      'printed blur up to ${mm(l.mostBlurMm)}, and the shapes '
      '${l.shapes.map((s) => s.name).join(', ')}.';
}

/// State of [CardDemo].
final class CardDemoState extends State<CardDemo> {
  final QrTestCard _card = QrTestCard.standard();
  late final Future<List<(QrCardCell, ui.Image)>> _views = cardViews(_card);
  String? _limits;

  void _scan(String name) {
    final read = scanTestCard(_card, _phones[name]!);
    setState(() => _limits = _report(name, QrCardLimits.of(_card, read)));
  }

  Widget _tile(QrCardCell cell, ui.Image image) => SizedBox(
    width: _card.boxMm * cardPreviewPxPerMm,
    child: Column(
      children: [
        SizedBox.square(
          dimension: _card.boxMm * cardPreviewPxPerMm,
          child: Center(child: RawImage(image: image)),
        ),
        Text(cell.label, style: const TextStyle(fontSize: 12)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      FutureBuilder(
        future: _views,
        builder: (_, s) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final row in _card.rows) ...[
              Text('${row.letter}  ${row.title}'),
              Wrap(
                children: [
                  for (final (cell, image)
                      in s.data ?? <(QrCardCell, ui.Image)>[])
                    if (cell.row == row) _tile(cell, image),
                ],
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          for (final name in _phones.keys)
            OutlinedButton(
              onPressed: () => _scan(name),
              child: Text('Scan with a $name phone'),
            ),
        ],
      ),
      if (_limits case final text?) Text(text),
    ],
  );
}
