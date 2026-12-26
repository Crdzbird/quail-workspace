import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

const List<String> _samples = [
  'https://example.com/menu',
  'http://bank.example@203.0.113.7:8080/login',
  'WIFI:T:WPA;S:quail;P:hello;;',
  'MECARD:N:Ada Quail;TEL:+34600000000;;',
  'BEGIN:VEVENT\nSUMMARY:Launch\nDTSTART:20270115T100000Z\nEND:VEVENT',
  'tel:+15550100',
];

String _risks(QrAction a) {
  final link = a.link;
  return switch (link) {
    null => '',
    _ when link.clean => 'goes to ${link.host}',
    _ =>
      'goes to ${link.host}; check: '
          '${link.risks.map((r) => r.name).join(', ')}',
  };
}

Widget _card(String payload) {
  final actions = actionsFor(ContentRegistry.standard().parse(payload));
  return SizedBox(
    width: 300,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: 120,
              child: QuailCode(
                data: payload,
                logo: QuailLogo.forContent(payload),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                for (final a in actions) Chip(label: Text(a.kind.name)),
              ],
            ),
            for (final a in actions)
              if (_risks(a).isNotEmpty) Text(_risks(a)),
          ],
        ),
      ),
    ),
  );
}

/// What a scanner can offer for each kind of code, with link previews.
Widget actionsDemo() => Wrap(
  spacing: 12,
  runSpacing: 12,
  children: [for (final p in _samples) _card(p)],
);
