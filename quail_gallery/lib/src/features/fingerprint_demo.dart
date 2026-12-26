import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

const List<String> _payloads = [
  'https://pay.example.com/to/anna',
  'https://pay.example.com/to/anne',
  'https://pay.example.com/to/anna?x',
  'https://pub.dev/packages/quail',
];

Widget _look(String data) {
  final look = fingerprintArt(data);
  return SizedBox(
    width: 150,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(dimension: 150, child: look.code()),
        const SizedBox(height: 4),
        Text(data, style: const TextStyle(fontSize: 11)),
        Text(
          look.features.join(', '),
          style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
        ),
      ],
    ),
  );
}

/// Payloads one character apart, each in its own fingerprint look.
Widget fingerprintDemo() => Wrap(
  spacing: 16,
  runSpacing: 16,
  children: [for (final p in _payloads) _look(p)],
);
